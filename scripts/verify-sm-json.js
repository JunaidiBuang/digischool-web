#!/usr/bin/env node
/**
 * DigiSchool.my — Automated JSON Verifier for Secondary School (Sekolah Menengah) Quiz Modules
 * Zero external dependencies (uses Node.js built-in `fs` and `path` only).
 *
 * Usage:
 *   node scripts/verify-sm-json.js                       # Verify all *.json files in data-sm/
 *   node scripts/verify-sm-json.js data-sm/sample-sm.json
 *   node scripts/verify-sm-json.js data-sm/ --min-questions=26 --recommended-questions=30
 */

'use strict';

const fs = require('fs');
const path = require('path');

const DEFAULT_DATA_DIR = path.resolve(process.cwd(), 'data-sm');
const DEFAULT_MIN_QUESTIONS = 26;
const DEFAULT_RECOMMENDED_QUESTIONS = 30;
const SESSION_QUESTION_COUNT = 20;

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

function isPlainObject(val) {
  return val !== null && typeof val === 'object' && !Array.isArray(val);
}

function isNonEmptyString(val) {
  return typeof val === 'string' && val.trim().length > 0;
}

function getBiFields(field) {
  if (!isPlainObject(field)) {
    return { bm: '', en: '', valid: false };
  }
  const bm = typeof field.bm === 'string' ? field.bm.trim() : '';
  const en = typeof field.en === 'string' ? field.en.trim() : '';
  return { bm, en, valid: bm.length > 0 && en.length > 0 };
}

function normalizeText(str) {
  return String(str || '')
    .trim()
    .replace(/\s+/g, ' ')
    .toLowerCase();
}

function stripSvgTags(svgStr) {
  return String(svgStr || '')
    .replace(/<[^>]+>/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

function validateSvgMarkup(rawSvg) {
  if (typeof rawSvg !== 'string' || !rawSvg.trim()) {
    return { ok: false, reason: 'SVG kosong / bukan rentetan' };
  }
  const trimmed = rawSvg.trim();
  if (!/^<svg\b/i.test(trimmed) || !/<\/svg>\s*$/i.test(trimmed)) {
    return { ok: false, reason: 'Markup SVG mesti bermula dengan <svg> dan berakhir dengan </svg>' };
  }
  if (/<script\b|<foreignObject\b|javascript:|on\w+\s*=/i.test(trimmed)) {
    return { ok: false, reason: 'SVG mengandungi tag/atribut tidak selamat (<script>, foreignObject, atau event handler)' };
  }
  return { ok: true };
}

function collectStrings(node, prefix, out) {
  if (node == null) return;
  if (typeof node === 'string') {
    out.push({ path: prefix, value: node });
    return;
  }
  if (Array.isArray(node)) {
    node.forEach((item, idx) => collectStrings(item, `${prefix}[${idx}]`, out));
    return;
  }
  if (typeof node === 'object') {
    Object.keys(node).forEach((key) => {
      collectStrings(node[key], prefix ? `${prefix}.${key}` : key, out);
    });
  }
}

// Safe arithmetic expression parser matching quiz-engine-sm.html
function evalSafeMathExpr(expr, env) {
  const tokens = String(expr || '').match(/\d+(?:\.\d+)?|[a-zA-Z_][a-zA-Z0-9_]*|[+\-*/()]/g);
  if (!tokens || tokens.length === 0) return 0;
  let pos = 0;

  function peek() { return tokens[pos]; }
  function consume() { return tokens[pos++]; }

  function parseExpr() {
    let val = parseTerm();
    while (peek() === '+' || peek() === '-') {
      const op = consume();
      const rhs = parseTerm();
      val = op === '+' ? val + rhs : val - rhs;
    }
    return val;
  }

  function parseTerm() {
    let val = parseFactor();
    while (peek() === '*' || peek() === '/') {
      const op = consume();
      const rhs = parseFactor();
      val = op === '*' ? val * rhs : (rhs !== 0 ? val / rhs : 0);
    }
    return val;
  }

  function parseFactor() {
    const t = peek();
    if (t === '-') {
      consume();
      return -parseFactor();
    }
    if (t === '+') {
      consume();
      return parseFactor();
    }
    if (t === '(') {
      consume();
      const val = parseExpr();
      if (peek() === ')') consume();
      return val;
    }
    consume();
    if (/^\d/.test(t)) return Number(t);
    if (env && Object.prototype.hasOwnProperty.call(env, t)) {
      const num = Number(env[t]);
      return Number.isNaN(num) ? 0 : num;
    }
    return 0;
  }

  return parseExpr();
}

function resolveParamAtRatio(spec, env, ratio) {
  if (!isPlainObject(spec)) return spec;
  if (spec.type === 'int') {
    const lo = Math.ceil(Number(spec.min != null ? spec.min : 1));
    const hi = Math.floor(Number(spec.max != null ? spec.max : 10));
    const clampedRatio = Math.max(0, Math.min(1, ratio));
    return lo + Math.round((hi - lo) * clampedRatio);
  }
  if (spec.type === 'pick' && Array.isArray(spec.values) && spec.values.length > 0) {
    const idx = Math.min(spec.values.length - 1, Math.floor(ratio * spec.values.length));
    return spec.values[idx];
  }
  if (typeof spec.expr === 'string') {
    return evalSafeMathExpr(spec.expr, env);
  }
  return spec.value != null ? spec.value : 0;
}

function resolveParamsSequential(params, ratioForKey) {
  const env = {};
  if (!isPlainObject(params)) return env;
  Object.keys(params).forEach((k, idx) => {
    env[k] = resolveParamAtRatio(params[k], env, ratioForKey(k, idx));
  });
  return env;
}

function resolveParamsTopological(params, ratioForKey) {
  const env = {};
  if (!isPlainObject(params)) return env;
  const keys = Object.keys(params);
  keys.forEach((k, idx) => {
    const spec = params[k];
    if (!isPlainObject(spec) || typeof spec.expr !== 'string') {
      env[k] = resolveParamAtRatio(spec, env, ratioForKey(k, idx));
    }
  });
  // Multi-pass resolution for chained expr parameters
  const exprKeys = keys.filter((k) => isPlainObject(params[k]) && typeof params[k].expr === 'string');
  for (let pass = 0; pass < Math.max(1, exprKeys.length); pass++) {
    exprKeys.forEach((k) => {
      env[k] = evalSafeMathExpr(params[k].expr, env);
    });
  }
  return env;
}

function interpolateTemplate(node, env) {
  if (node == null) return node;
  if (typeof node === 'string') {
    return node.replace(/\{\{\s*([^}]+)\s*\}\}/g, (_, rawKey) => {
      const key = rawKey.trim();
      if (key.includes('.')) {
        const parts = key.split('.');
        const base = env[parts[0]];
        if (base && typeof base === 'object' && parts[1] in base) return String(base[parts[1]]);
      }
      if (Object.prototype.hasOwnProperty.call(env, key)) {
        const v = env[key];
        return typeof v === 'object' ? JSON.stringify(v) : String(v);
      }
      return String(evalSafeMathExpr(key, env));
    });
  }
  if (Array.isArray(node)) return node.map((item) => interpolateTemplate(item, env));
  if (typeof node === 'object') {
    const out = {};
    Object.keys(node).forEach((k) => {
      out[k] = interpolateTemplate(node[k], env);
    });
    return out;
  }
  return node;
}

// ---------------------------------------------------------------------------
// Artifact, Placeholder, Answer-Leak & Expandable Similarity Scanners
// ---------------------------------------------------------------------------

const ARTIFACT_PATTERNS = [
  { regex: /\b(TODO|TBD|FIXME|XXX)\b/, label: 'Penanda TODO/TBD/FIXME tertinggal' },
  { regex: /\blorem\s+ipsum\b/i, label: 'Teks contoh "lorem ipsum" tertinggal' },
  { regex: /\bplaceholder\b/i, label: 'Perkataan "placeholder" tertinggal' },
  { regex: /\bundefined\b/, label: 'Nilai "undefined" tertinggal' },
  { regex: /\bNaN\b/, label: 'Nilai "NaN" tertinggal' },
  { regex: /tanpa\s+bocor\s+jawapan/i, label: 'Frasa teknikal dalaman ("tanpa bocor jawapan") terdedah kepada murid' },
  { regex: /\[insert[^\]]*\]|\<insert[^>]*\>/i, label: 'Templat "[insert ...]" tertinggal' },
  { regex: /\?\?+/, label: 'Tanda soal berganda ("??") mencurigakan' },
  { regex: /\\n/, label: 'Aksara "\\n" mentah dikesan dalam teks (akan terpapar sebagai \\n literal)' },
  { regex: /\uFFFD/, label: 'Aksara rosak (UTF-8 replacement character) dikesan' }
];

function scanArtifacts(node, prefix, { allowTemplates = false } = {}) {
  const errors = [];
  const warnings = [];
  const strings = [];
  collectStrings(node, prefix, strings);

  strings.forEach(({ path: fieldPath, value }) => {
    if (!allowTemplates && /\{\{[^}]+\}\}/.test(value)) {
      errors.push(`${fieldPath}: Templat belum diisi ({{...}}) tertinggal dalam data statik`);
    }
    ARTIFACT_PATTERNS.forEach(({ regex, label }) => {
      if (regex.test(value)) {
        warnings.push(`${fieldPath}: ${label}`);
      }
    });
  });

  return { errors, warnings };
}

function scanDirectAnswerLeak(q, labelPrefix, correctOption) {
  const warnings = [];
  const ansBm = correctOption.bm.trim();
  const ansEn = correctOption.en.trim();

  const surfaces = [
    { name: 'prompt', val: q.prompt },
    { name: 'svg', val: q.svg, isSvg: true },
    { name: 'scratchEquation', val: q.scratchEquation },
    { name: 'practiceGuide', val: q.practiceGuide },
    { name: 'clue', val: q.clue || q.hint }
  ];

  const allOptBm = Array.isArray(q.options) ? q.options.map((o) => (isPlainObject(o) ? String(o.bm || '').trim() : '')).filter(Boolean) : [];
  const allOptEn = Array.isArray(q.options) ? q.options.map((o) => (isPlainObject(o) ? String(o.en || '').trim() : '')).filter(Boolean) : [];

  surfaces.forEach(({ name, val, isSvg }) => {
    if (!val) return;
    ['bm', 'en'].forEach((lang) => {
      let text = '';
      if (typeof val === 'string') text = val;
      else if (Array.isArray(val)) text = val.join(' ');
      else if (isPlainObject(val) && Array.isArray(val[lang])) text = val[lang].join(' ');
      else if (isPlainObject(val) && typeof val[lang] === 'string') text = val[lang];
      if (!text) return;

      const cleanText = isSvg ? stripSvgTags(text) : text;
      const targetAns = lang === 'bm' ? ansBm : ansEn;
      const allOpts = lang === 'bm' ? allOptBm : allOptEn;

      if (/\b(jawapan\s*(tepat|betul)?|correct\s*answer|answer)\s*[:=]/i.test(cleanText)) {
        warnings.push(`${labelPrefix}.${name}.${lang}: Kemungkinan label jawapan langsung dikesan ("${cleanText.slice(0, 80)}")`);
      }

      if (name === 'scratchEquation' || name === 'practiceGuide' || name === 'clue') {
        if (/\d+\s*[÷/]\s*\d+[^?]*=\s*\d+/.test(cleanText) || /\d+\s*[×x*÷/]\s*\d+\s*=\s*\d+\s*[→,]/.test(cleanText)) {
          warnings.push(`${labelPrefix}.${name}.${lang}: Kemungkinan kebocoran langkah kiraan pertengahan atau separa jawapan ("${cleanText.slice(0, 80)}")`);
        }
      }

      if ((name === 'svg' || name === 'scratchEquation') && targetAns.length >= 3) {
        const listedOptionsCount = allOpts.filter((opt) => opt && cleanText.includes(opt)).length;
        if (cleanText.includes(targetAns) && listedOptionsCount < 2) {
          warnings.push(`${labelPrefix}.${name}.${lang}: Kemungkinan kebocoran jawapan tepat "${targetAns}" pada paparan soalan`);
        }
      }

      if (name === 'prompt' && targetAns.length >= 2) {
        const escaped = targetAns.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
        const parenRegex = new RegExp(`\\(\\s*${escaped}\\s*\\)`, 'i');
        if (parenRegex.test(cleanText)) {
          warnings.push(`${labelPrefix}.${name}.${lang}: Kemungkinan kebocoran jawapan dalam kurungan "(${targetAns})"`);
        }
      }
    });
  });

  return warnings;
}

function buildPromptSkeleton(text) {
  return String(text || '')
    .replace(/−/g, '-')
    .replace(/-?\d+(?:\.\d+)?/g, '#')
    .replace(/\s+/g, ' ')
    .trim()
    .toLowerCase();
}

function tokenizeForSimilarity(text) {
  const skel = buildPromptSkeleton(text);
  const tokens = skel.match(/[a-z]+|[+\-*/=()]|#/g) || [];
  return { skel, tokens };
}

function analyzeExpandableSetSimilarity(questionMetaList) {
  const warnings = [];
  const skeletonGroups = new Map();

  const tokenized = questionMetaList.map((item) => {
    const { skel, tokens } = tokenizeForSimilarity(item.rawPromptBm);
    const wordCount = (skel.match(/[a-z]+/g) || []).length;
    if (wordCount >= 6) {
      if (!skeletonGroups.has(skel)) skeletonGroups.set(skel, []);
      skeletonGroups.get(skel).push(item.id);
    }
    return { id: item.id, skel, tokens: new Set(tokens), wordCount };
  });

  skeletonGroups.forEach((ids, skel) => {
    if (ids.length >= 2) {
      warnings.push(
        `Expandable Set: ${ids.length} soalan berkongsi rangka teks yang terlalu mirip (${ids.join(', ')}): "${skel.slice(0, 90)}"`
      );
    }
  });

  // Pairwise Jaccard check for longer contextual prompts (>= 8 words)
  const flaggedPairs = new Set();
  for (let i = 0; i < tokenized.length; i++) {
    if (tokenized[i].wordCount < 8) continue;
    for (let j = i + 1; j < tokenized.length; j++) {
      if (tokenized[j].wordCount < 8) continue;
      if (tokenized[i].skel === tokenized[j].skel) continue; // Already reported above

      let inter = 0;
      tokenized[i].tokens.forEach((t) => {
        if (tokenized[j].tokens.has(t)) inter++;
      });
      const union = tokenized[i].tokens.size + tokenized[j].tokens.size - inter;
      const sim = union > 0 ? inter / union : 0;
      if (sim >= 0.88) {
        const pairKey = `${tokenized[i].id}::${tokenized[j].id}`;
        if (!flaggedPairs.has(pairKey)) {
          flaggedPairs.add(pairKey);
          warnings.push(
            `Expandable Set: Konteks soalan terlalu mirip (${Math.round(sim * 100)}%) antara ${tokenized[i].id} dan ${tokenized[j].id}.`
          );
        }
      }
    }
  }

  return warnings;
}

// ---------------------------------------------------------------------------
// Section Validators
// ---------------------------------------------------------------------------

function validateMetaAndNotes(data) {
  const errors = [];
  const warnings = [];

  if (!isPlainObject(data.meta)) {
    errors.push('Objek `meta` tiada atau tidak sah.');
    return { errors, warnings };
  }

  const meta = data.meta;

  if (!getBiFields(meta.grade).valid) {
    errors.push('`meta.grade` mesti mengandungi teks tidak kosong bagi kedua-dua `bm` dan `en`.');
  }
  if (!getBiFields(meta.chapter).valid) {
    errors.push('`meta.chapter` mesti mengandungi teks tidak kosong bagi kedua-dua `bm` dan `en`.');
  }
  if (!getBiFields(meta.title).valid) {
    errors.push('`meta.title` mesti mengandungi teks tidak kosong bagi kedua-dua `bm` dan `en`.');
  }

  const notesObj = data.notaKonsep || meta.notaKonsep || meta.notes;
  if (!notesObj) {
    errors.push('`notaKonsep` (atau `meta.notes`) tiada.');
  } else if (isPlainObject(notesObj)) {
    if (Array.isArray(notesObj.sections)) {
      if (!getBiFields(notesObj.title).valid) {
        errors.push('`notaKonsep` / `meta.notes.title` mesti mempunyai kedua-dua `bm` dan `en`.');
      }
      if (notesObj.sections.length === 0) {
        errors.push('`notaKonsep` / `meta.notes.sections` tidak boleh kosong.');
      } else {
        notesObj.sections.forEach((sec, idx) => {
          const secPrefix = `notaKonsep.sections[${idx}]`;
          if (!isPlainObject(sec)) {
            errors.push(`${secPrefix}: mesti berbentuk objek.`);
            return;
          }
          if (!getBiFields(sec.heading).valid) {
            errors.push(`${secPrefix}.heading: mesti mengandungi \`bm\` dan \`en\`.`);
          }
          if (!getBiFields(sec.body).valid) {
            errors.push(`${secPrefix}.body: mesti mengandungi \`bm\` dan \`en\`.`);
          }
          ['heading', 'body', 'tip', 'example', 'highlight'].forEach((nKey) => {
            if (isPlainObject(sec[nKey])) {
              ['bm', 'en'].forEach((lang) => {
                const txt = typeof sec[nKey][lang] === 'string' ? sec[nKey][lang] : '';
                if (/\\n/.test(txt)) {
                  errors.push(`${secPrefix}.${nKey}.${lang}: Mengandungi "\\n" mentah yang akan terpapar secara literal.`);
                } else if ((nKey === 'heading' || nKey === 'body') && /\r?\n/.test(txt)) {
                  warnings.push(`${secPrefix}.${nKey}.${lang}: Mengandungi pemisah baris dalam medan teks sebaris.`);
                }
              });
            }
          });
          if (sec.svg != null) {
            if (isPlainObject(sec.svg)) {
              ['bm', 'en'].forEach((lang) => {
                if (!isNonEmptyString(sec.svg[lang])) {
                  errors.push(`${secPrefix}.svg.${lang}: SVG Nota Konsep kosong.`);
                } else {
                  const chk = validateSvgMarkup(sec.svg[lang]);
                  if (!chk.ok) errors.push(`${secPrefix}.svg.${lang}: ${chk.reason}`);
                }
              });
            } else if (typeof sec.svg === 'string') {
              const chk = validateSvgMarkup(sec.svg);
              if (!chk.ok) errors.push(`${secPrefix}.svg: ${chk.reason}`);
            } else {
              errors.push(`${secPrefix}.svg: format tidak sah.`);
            }
          }
        });
      }
    } else if (!getBiFields(notesObj).valid) {
      errors.push('`notaKonsep` mesti mengandungi versi `bm` dan `en` (atau struktur `title` + `sections`).');
    }
  } else {
    errors.push('`notaKonsep` / `meta.notes` mesti berbentuk objek.');
  }

  return { errors, warnings };
}

function validateMethodObject(methods, qLabel) {
  const errors = [];
  const warnings = [];

  if (!isPlainObject(methods)) {
    errors.push(`${qLabel}: Medan \`methods\` tiada — tutorial pembetulan 2 kaedah wajib disediakan.`);
    return { errors, warnings };
  }

  ['m1', 'm2'].forEach((mKey) => {
    const mObj = methods[mKey];
    if (!isPlainObject(mObj)) {
      errors.push(`${qLabel}.methods.${mKey}: Tiada atau bukan objek.`);
      return;
    }
    if (!getBiFields(mObj.title).valid) {
      errors.push(`${qLabel}.methods.${mKey}.title: Tajuk kaedah mesti mempunyai \`bm\` dan \`en\`.`);
    }
    if (!Array.isArray(mObj.steps) || mObj.steps.length < 2) {
      errors.push(`${qLabel}.methods.${mKey}.steps: Mesti mempunyai sekurang-kurangnya 2 langkah berperingkat yang lengkap (kini: ${Array.isArray(mObj.steps) ? mObj.steps.length : 0}).`);
      return;
    }
    if (mObj.steps.length < 4) {
      warnings.push(`${qLabel}.methods.${mKey}.steps: Disyorkan sekurang-kurangnya 4 langkah baby step berperingkat tanpa lompatan langkah (kini: ${mObj.steps.length}).`);
    }
    mObj.steps.forEach((step, sIdx) => {
      const sLabel = `${qLabel}.methods.${mKey}.steps[${sIdx}]`;
      if (!isPlainObject(step)) {
        errors.push(`${sLabel}: Langkah mesti berbentuk objek \`{ bm, en }\`.`);
        return;
      }
      if (!getBiFields(step).valid) {
        errors.push(`${sLabel}: Teks langkah mesti mengandungi \`bm\` dan \`en\`.`);
      }
      if (step.svg != null && step.svg !== '') {
        if (isPlainObject(step.svg)) {
          ['bm', 'en'].forEach((lang) => {
            if (!isNonEmptyString(step.svg[lang])) {
              warnings.push(`${sLabel}.svg.${lang}: SVG langkah kosong.`);
            } else {
              const chk = validateSvgMarkup(step.svg[lang]);
              if (!chk.ok) errors.push(`${sLabel}.svg.${lang}: ${chk.reason}`);
            }
          });
        } else if (typeof step.svg === 'string') {
          const chk = validateSvgMarkup(step.svg);
          if (!chk.ok) errors.push(`${sLabel}.svg: ${chk.reason}`);
        }
      }
    });
  });

  if (isPlainObject(methods.m1) && isPlainObject(methods.m2)) {
    const t1 = normalizeText(getBiFields(methods.m1.title).bm);
    const t2 = normalizeText(getBiFields(methods.m2.title).bm);
    if (t1 && t1 === t2) {
      warnings.push(`${qLabel}.methods: Tajuk Kaedah 1 dan Kaedah 2 adalah sama ("${t1}"). Pastikan 2 kaedah berbeza.`);
    }
  }

  return { errors, warnings };
}

function validateQuestionCard(q, idx, { isGenerated = false, prefixOverride = null } = {}) {
  const errors = [];
  const warnings = [];
  const qId = isNonEmptyString(q && q.id) ? q.id.trim() : `#${idx + 1}`;
  const qLabel = prefixOverride || `questions[${idx}] (${qId})`;

  if (!isPlainObject(q)) {
    errors.push(`${qLabel}: Kad soalan mesti berbentuk objek.`);
    return { errors, warnings, rawPromptBm: '', promptBm: '', promptEn: '', id: qId, difficulty: 'medium' };
  }

  if (!isNonEmptyString(q.id)) {
    warnings.push(`${qLabel}: Medan \`id\` tiada atau kosong.`);
  }

  if (!isNonEmptyString(q.subtopic_id)) {
    errors.push(`${qLabel}: Medan \`subtopic_id\` tiada atau kosong.`);
  }
  const subLabel = getBiFields(q.subtopic_label);
  if (!subLabel.valid) {
    errors.push(`${qLabel}: Medan \`subtopic_label\` mesti mengandungi \`bm\` dan \`en\`.`);
  }

  const prompt = getBiFields(q.prompt);
  if (!prompt.valid) {
    errors.push(`${qLabel}: Medan \`prompt\` mesti mengandungi \`bm\` dan \`en\`.`);
  }

  if (q.svg != null && q.svg !== '') {
    if (isPlainObject(q.svg)) {
      ['bm', 'en'].forEach((lang) => {
        if (!isNonEmptyString(q.svg[lang])) {
          errors.push(`${qLabel}.svg.${lang}: SVG soalan kosong.`);
        } else {
          const chk = validateSvgMarkup(q.svg[lang]);
          if (!chk.ok) errors.push(`${qLabel}.svg.${lang}: ${chk.reason}`);
        }
      });
    } else if (typeof q.svg === 'string') {
      const chk = validateSvgMarkup(q.svg);
      if (!chk.ok) errors.push(`${qLabel}.svg: ${chk.reason}`);
    } else {
      errors.push(`${qLabel}.svg: Format SVG tidak sah.`);
    }
  }

  let correctOption = null;
  if (!Array.isArray(q.options) || q.options.length !== 4) {
    errors.push(`${qLabel}.options: Mesti mengandungi tepat 4 pilihan jawapan (kini: ${Array.isArray(q.options) ? q.options.length : 0}).`);
  } else {
    const bmSet = new Set();
    const enSet = new Set();
    const parsedOptions = [];

    q.options.forEach((opt, oIdx) => {
      const optBi = getBiFields(opt);
      if (!optBi.valid) {
        errors.push(`${qLabel}.options[${oIdx}]: Pilihan mesti mengandungi \`bm\` dan \`en\` yang tidak kosong.`);
      } else {
        const bmNorm = normalizeText(optBi.bm);
        const enNorm = normalizeText(optBi.en);
        if (bmSet.has(bmNorm)) {
          errors.push(`${qLabel}.options[${oIdx}]: Pilihan BM pendua dikesan ("${optBi.bm}").`);
        }
        if (enSet.has(enNorm)) {
          errors.push(`${qLabel}.options[${oIdx}]: Pilihan EN pendua dikesan ("${optBi.en}").`);
        }
        bmSet.add(bmNorm);
        enSet.add(enNorm);
      }
      parsedOptions.push(optBi);
    });

    const hasAnsIdx = typeof q.answerIndex === 'number' && Number.isInteger(q.answerIndex);
    const hasAnsField = q.answer !== undefined || q.correctAnswer !== undefined;

    if (hasAnsIdx) {
      if (q.answerIndex < 0 || q.answerIndex >= 4) {
        errors.push(`${qLabel}.answerIndex: Nilai (${q.answerIndex}) mesti berada dalam julat 0 hingga 3.`);
      } else {
        correctOption = parsedOptions[q.answerIndex];
        if (!correctOption || !correctOption.valid) {
          errors.push(`${qLabel}.answerIndex: Pilihan pada indeks ${q.answerIndex} tidak sah.`);
        }
      }
    } else if (!hasAnsField) {
      errors.push(`${qLabel}: Medan \`answerIndex\` (0..3) tiada.`);
    }

    if (hasAnsField) {
      const ansVal = q.answer !== undefined ? q.answer : q.correctAnswer;
      let matchIdx = -1;
      if (isPlainObject(ansVal)) {
        const ansBi = getBiFields(ansVal);
        matchIdx = parsedOptions.findIndex(
          (o) => normalizeText(o.bm) === normalizeText(ansBi.bm) && normalizeText(o.en) === normalizeText(ansBi.en)
        );
      } else if (typeof ansVal === 'string') {
        const norm = normalizeText(ansVal);
        matchIdx = parsedOptions.findIndex(
          (o) => normalizeText(o.bm) === norm || normalizeText(o.en) === norm
        );
      }
      if (matchIdx === -1) {
        errors.push(`${qLabel}: Jawapan betul (\`answer\`/\`correctAnswer\`) tidak sepadan dengan mana-mana daripada 4 pilihan.`);
      } else if (hasAnsIdx && matchIdx !== q.answerIndex) {
        errors.push(`${qLabel}: Konflik antara \`answerIndex\` (${q.answerIndex}) dan \`answer\` (indeks ${matchIdx}).`);
      } else if (!correctOption) {
        correctOption = parsedOptions[matchIdx];
      }
    }
  }

  const methodRes = validateMethodObject(q.methods, qLabel);
  errors.push(...methodRes.errors);
  warnings.push(...methodRes.warnings);

  if (!isGenerated) {
    const artRes = scanArtifacts(q, qLabel, { allowTemplates: false });
    errors.push(...artRes.errors);
    warnings.push(...artRes.warnings);
  }

  if (correctOption && correctOption.valid) {
    const leakWarnings = scanDirectAnswerLeak(q, qLabel, correctOption);
    warnings.push(...leakWarnings);
  }

  const diff = typeof q.difficulty === 'string' ? q.difficulty.trim().toLowerCase() : 'medium';

  return {
    errors,
    warnings,
    id: qId,
    rawPromptBm: prompt.bm,
    promptBm: normalizeText(prompt.bm),
    promptEn: normalizeText(prompt.en),
    subtopicId: isNonEmptyString(q.subtopic_id) ? q.subtopic_id.trim() : '',
    subtopicLabelBm: subLabel.bm,
    subtopicLabelEn: subLabel.en,
    difficulty: diff
  };
}

function estimateGeneratorCapacity(params) {
  if (!isPlainObject(params)) return 1;
  let total = 1;
  Object.keys(params).forEach((k) => {
    const spec = params[k];
    if (!isPlainObject(spec)) return;
    if (spec.type === 'int') {
      const lo = Math.ceil(Number(spec.min != null ? spec.min : 1));
      const hi = Math.floor(Number(spec.max != null ? spec.max : 10));
      total *= Math.max(1, hi - lo + 1);
    } else if (spec.type === 'pick' && Array.isArray(spec.values) && spec.values.length > 0) {
      total *= spec.values.length;
    }
  });
  return total;
}

function validateGenerator(gen, gIdx) {
  const errors = [];
  const warnings = [];
  const gId = isNonEmptyString(gen && gen.id) ? gen.id.trim() : `gen-${gIdx}`;
  const gLabel = `generators[${gIdx}] (${gId})`;

  if (!isPlainObject(gen)) {
    errors.push(`${gLabel}: Penjana mesti berbentuk objek.`);
    return { errors, warnings, count: 0, id: gId };
  }

  const count = Math.max(1, Math.min(20, parseInt(gen.count || 1, 10) || 1));

  if (!isPlainObject(gen.params) || Object.keys(gen.params).length === 0) {
    errors.push(`${gLabel}: Penjana wajib mempunyai objek \`params\` dengan sekurang-kurangnya 1 parameter variasi.`);
  }

  const artRes = scanArtifacts(gen, gLabel, { allowTemplates: true });
  errors.push(...artRes.errors);
  warnings.push(...artRes.warnings);

  const strings = [];
  collectStrings(gen, gLabel, strings);
  const paramKeys = isPlainObject(gen.params) ? Object.keys(gen.params) : [];
  strings.forEach(({ path: p, value }) => {
    const matches = value.match(/\{\{\s*([^}]+)\s*\}\}/g) || [];
    matches.forEach((tok) => {
      const inner = tok.slice(2, -2).trim();
      const withoutProps = inner.replace(/\.[a-zA-Z_][a-zA-Z0-9_]*/g, '');
      const identifiers = withoutProps.match(/[a-zA-Z_][a-zA-Z0-9_]*/g) || [];
      identifiers.forEach((ident) => {
        if (!paramKeys.includes(ident)) {
          errors.push(`${p}: Pemboleh ubah templat \`${ident}\` dalam "${tok}" tiada dalam \`params\`.`);
        }
      });
    });
  });

  // Check combinatorial capacity vs requested count
  const comboCapacity = estimateGeneratorCapacity(gen.params);
  if (comboCapacity < count) {
    errors.push(`${gLabel}: Ruang kombinasi parameter (${comboCapacity}) lebih kecil daripada \`count\` (${count}) — tidak dapat menjana ${count} variasi unik.`);
  }

  // Check param declaration order (quiz-engine-sm.html evaluates Object.keys(gen.params) sequentially)
  if (isPlainObject(gen.params)) {
    const seenParams = new Set();
    paramKeys.forEach((k) => {
      const spec = gen.params[k];
      if (isPlainObject(spec) && typeof spec.expr === 'string') {
        const deps = spec.expr.match(/[a-zA-Z_][a-zA-Z0-9_]*/g) || [];
        deps.forEach((dep) => {
          if (paramKeys.includes(dep) && !seenParams.has(dep)) {
            warnings.push(
              `${gLabel}.params.${k}: Ungkapan "${spec.expr}" merujuk \`${dep}\` yang ditakrifkan selepasnya (berisiko bernilai 0 dalam penilaian berjujukan \`quiz-engine-sm.html\`).`
            );
          }
        });
      }
      seenParams.add(k);
    });
  }

  // Multi-trial instantiation check (both topological & sequential)
  const trialRatios = [0, 0.25, 0.5, 0.75, 1.0];
  let seqCollisionReported = false;
  let topoCollisionReported = false;
  const generatedPromptSamples = new Set();

  trialRatios.forEach((baseRatio, tIdx) => {
    const ratioFn = (_, kIdx) => ((baseRatio + kIdx * 0.17) % 1);

    // 1. Sequential simulation (matches exact engine runtime order)
    const seqEnv = resolveParamsSequential(gen.params, ratioFn);
    const seqOptions = interpolateTemplate(gen.options, seqEnv);
    if (Array.isArray(seqOptions) && seqOptions.length === 4 && !seqCollisionReported) {
      const bmSet = new Set(seqOptions.map((o) => normalizeText(o && o.bm)));
      const enSet = new Set(seqOptions.map((o) => normalizeText(o && o.en)));
      if (bmSet.size !== 4 || enSet.size !== 4) {
        seqCollisionReported = true;
        errors.push(
          `${gLabel}: Penilaian parameter secara berjujukan (seperti \`quiz-engine-sm.html\`) menghasilkan pilihan jawapan bertindih/tidak unik pada ujian #${tIdx + 1}: [${seqOptions.map((o) => (o && o.bm) || '').join(', ')}]. Susun semula kunci \`params\` mengikut urutan kebergantungan.`
        );
      }
    }

    // 2. Topological simulation (validates intended math formulas)
    const topoEnv = resolveParamsTopological(gen.params, ratioFn);
    const topoPrompt = interpolateTemplate(gen.prompt, topoEnv);
    if (isPlainObject(topoPrompt) && topoPrompt.bm) {
      generatedPromptSamples.add(normalizeText(topoPrompt.bm));
    }

    const sampleCard = {
      id: `${gId}-trial-${tIdx + 1}`,
      subtopic_id: gen.subtopic_id,
      subtopic_label: gen.subtopic_label,
      difficulty: gen.difficulty,
      scratchEquation: interpolateTemplate(gen.scratchEquation, topoEnv),
      practiceGuide: interpolateTemplate(gen.practiceGuide, topoEnv),
      prompt: topoPrompt,
      svg: interpolateTemplate(gen.svg, topoEnv),
      options: interpolateTemplate(gen.options, topoEnv),
      answerIndex: gen.answerIndex != null ? gen.answerIndex : 0,
      explain: interpolateTemplate(gen.explain, topoEnv),
      methods: interpolateTemplate(gen.methods, topoEnv)
    };

    if (tIdx === 2) {
      // Full card structural check on midpoint trial
      const cardRes = validateQuestionCard(sampleCard, gIdx, {
        isGenerated: false,
        prefixOverride: `${gLabel} (sampel terhasil)`
      });
      errors.push(...cardRes.errors);
      warnings.push(...cardRes.warnings);
    } else if (Array.isArray(sampleCard.options) && sampleCard.options.length === 4 && !topoCollisionReported) {
      const bmSet = new Set(sampleCard.options.map((o) => normalizeText(o && o.bm)));
      const enSet = new Set(sampleCard.options.map((o) => normalizeText(o && o.en)));
      if (bmSet.size !== 4 || enSet.size !== 4) {
        topoCollisionReported = true;
        errors.push(
          `${gLabel}: Formula penjana menghasilkan pilihan pendua pada ujian #${tIdx + 1}: [${sampleCard.options.map((o) => (o && o.bm) || '').join(', ')}].`
        );
      }
    }
  });

  if (count > 1 && generatedPromptSamples.size < Math.min(2, count)) {
    warnings.push(`${gLabel}: Variasi \`prompt\` terhasil kelihatan tidak berubah merentasi nilai parameter berbeza.`);
  }

  return { errors, warnings, count, id: gId, comboCapacity };
}

// ---------------------------------------------------------------------------
// File Verification Entry
// ---------------------------------------------------------------------------

function verifyFile(filePath, minQuestions, recommendedQuestions = DEFAULT_RECOMMENDED_QUESTIONS) {
  const absPath = path.resolve(filePath);
  const relPath = path.relative(process.cwd(), absPath) || absPath;
  const errors = [];
  const warnings = [];

  let raw;
  try {
    raw = fs.readFileSync(absPath, 'utf8');
  } catch (err) {
    return {
      file: relPath,
      status: 'FAIL',
      stats: null,
      errors: [`Gagal membaca fail: ${err.message}`],
      warnings: []
    };
  }

  if (raw.charCodeAt(0) === 0xFEFF) {
    warnings.push('Fail mempunyai UTF-8 BOM di permulaan; disyorkan simpan sebagai UTF-8 tanpa BOM.');
    raw = raw.slice(1);
  }

  let data;
  try {
    data = JSON.parse(raw);
  } catch (err) {
    return {
      file: relPath,
      status: 'FAIL',
      stats: null,
      errors: [`Format JSON tidak sah (JSON.parse gagal): ${err.message}`],
      warnings
    };
  }

  if (!isPlainObject(data)) {
    return {
      file: relPath,
      status: 'FAIL',
      stats: null,
      errors: ['Akar JSON mesti berbentuk objek `{ ... }`.'],
      warnings
    };
  }

  // 1. Meta & Nota Konsep
  const metaRes = validateMetaAndNotes(data);
  errors.push(...metaRes.errors);
  warnings.push(...metaRes.warnings);

  const metaArt = scanArtifacts(data.meta, 'meta', { allowTemplates: false });
  errors.push(...metaArt.errors);
  warnings.push(...metaArt.warnings);

  // 2. Questions & Duplicate Detection
  const staticQuestions = Array.isArray(data.questions) ? data.questions : [];
  const generators = Array.isArray(data.generators) ? data.generators : [];

  if (staticQuestions.length === 0 && generators.length === 0) {
    errors.push('Tiada tatasusunan `questions` atau `generators` yang sah ditemui.');
  }

  const seenIds = new Map();
  const seenPromptsBm = new Map();
  const seenPromptsEn = new Map();
  const subtopicLabels = new Map();
  const similarityInputs = [];
  const diffCounts = { easy: 0, medium: 0, hard: 0 };
  let duplicateCount = 0;

  staticQuestions.forEach((q, idx) => {
    const res = validateQuestionCard(q, idx);
    errors.push(...res.errors);
    warnings.push(...res.warnings);

    if (res.difficulty === 'easy') diffCounts.easy++;
    else if (res.difficulty === 'hard') diffCounts.hard++;
    else diffCounts.medium++;

    if (res.rawPromptBm) {
      similarityInputs.push({ id: res.id, rawPromptBm: res.rawPromptBm });
    }

    if (res.id && !res.id.startsWith('#')) {
      if (seenIds.has(res.id)) {
        errors.push(`questions[${idx}]: ID pendua "${res.id}" (sudah digunakan pada ${seenIds.get(res.id)}).`);
      } else {
        seenIds.set(res.id, `questions[${idx}]`);
      }
    }

    if (res.promptBm) {
      if (seenPromptsBm.has(res.promptBm)) {
        duplicateCount++;
        errors.push(`questions[${idx}] (${res.id}): Soalan pendua BM dikesan — sama dengan ${seenPromptsBm.get(res.promptBm)}.`);
      } else {
        seenPromptsBm.set(res.promptBm, `questions[${idx}] (${res.id})`);
      }
    }
    if (res.promptEn) {
      if (seenPromptsEn.has(res.promptEn)) {
        errors.push(`questions[${idx}] (${res.id}): Soalan pendua EN dikesan — sama dengan ${seenPromptsEn.get(res.promptEn)}.`);
      } else {
        seenPromptsEn.set(res.promptEn, `questions[${idx}] (${res.id})`);
      }
    }

    if (res.subtopicId && res.subtopicLabelBm) {
      const prev = subtopicLabels.get(res.subtopicId);
      const currSig = `${res.subtopicLabelBm}||${res.subtopicLabelEn}`;
      if (prev && prev !== currSig) {
        warnings.push(`questions[${idx}] (${res.id}): \`subtopic_label\` bagi \`${res.subtopicId}\` tidak konsisten ("${currSig}" vs "${prev}").`);
      } else {
        subtopicLabels.set(res.subtopicId, currSig);
      }
    }
  });

  // 3. Generators (Expandable Question Set dynamic cards)
  let generatedSlotCount = 0;
  let totalGeneratorComboSpace = 0;
  generators.forEach((gen, gIdx) => {
    const gRes = validateGenerator(gen, gIdx);
    errors.push(...gRes.errors);
    warnings.push(...gRes.warnings);
    generatedSlotCount += gRes.count;
    totalGeneratorComboSpace += (gRes.comboCapacity || 0);
    if (gRes.id) {
      if (seenIds.has(gRes.id)) {
        errors.push(`generators[${gIdx}]: ID pendua "${gRes.id}".`);
      } else {
        seenIds.set(gRes.id, `generators[${gIdx}]`);
      }
    }
  });

  // 4. Expandable Question Set capacity & similarity checks
  const uniqueStaticCount = seenPromptsBm.size || staticQuestions.length;
  const totalEffectivePool = uniqueStaticCount + generatedSlotCount;

  if (totalEffectivePool < minQuestions) {
    errors.push(
      `Expandable Set: Bilangan soalan unik terlalu kecil (${uniqueStaticCount} kad statik` +
      (generatedSlotCount > 0 ? ` + ${generatedSlotCount} slot penjana = ${totalEffectivePool}` : '') +
      `); minimum ${minQuestions} kad unik diperlukan untuk sesi ${SESSION_QUESTION_COUNT} soalan yang boleh dijana semula.`
    );
  } else if (totalEffectivePool < recommendedQuestions) {
    warnings.push(
      `Expandable Set: Jumlah pool ${totalEffectivePool} kad melepasi minimum (${minQuestions}) tetapi di bawah sasaran optimum ${recommendedQuestions}+ kad untuk janaan semula berulang tanpa ulangan ketara.`
    );
  }

  if (uniqueStaticCount < minQuestions && totalEffectivePool >= minQuestions) {
    warnings.push(
      `Expandable Set: Kad statik hanya ${uniqueStaticCount} (< ${minQuestions}), bergantung pada ${generatedSlotCount} slot penjana untuk mencapai ${totalEffectivePool} kad.`
    );
  }

  if (subtopicLabels.size < 2 && totalEffectivePool >= minQuestions) {
    warnings.push(`Expandable Set: Kepelbagaian subtopik rendah (hanya ${subtopicLabels.size} subtopik).`);
  }

  const similarityWarnings = analyzeExpandableSetSimilarity(similarityInputs);
  warnings.push(...similarityWarnings);

  return {
    file: relPath,
    status: errors.length === 0 ? 'PASS' : 'FAIL',
    stats: {
      staticQuestions: staticQuestions.length,
      uniqueStaticPrompts: uniqueStaticCount,
      duplicatePrompts: duplicateCount,
      generators: generators.length,
      generatedSlots: generatedSlotCount,
      generatorComboSpace: totalGeneratorComboSpace,
      effectivePool: totalEffectivePool,
      subtopics: subtopicLabels.size,
      difficulty: diffCounts
    },
    errors,
    warnings
  };
}

// ---------------------------------------------------------------------------
// CLI Runner
// ---------------------------------------------------------------------------

function resolveTargets(args) {
  let minQuestions = DEFAULT_MIN_QUESTIONS;
  let recommendedQuestions = DEFAULT_RECOMMENDED_QUESTIONS;
  let strictWarnings = false;
  const rawPaths = [];

  args.forEach((arg) => {
    if (arg.startsWith('--min-questions=')) {
      const n = parseInt(arg.split('=')[1], 10);
      if (!Number.isNaN(n) && n > 0) minQuestions = n;
    } else if (arg.startsWith('--recommended-questions=')) {
      const n = parseInt(arg.split('=')[1], 10);
      if (!Number.isNaN(n) && n > 0) recommendedQuestions = n;
    } else if (arg === '--strict-warnings') {
      strictWarnings = true;
    } else if (arg === '--help' || arg === '-h') {
      console.log('Penggunaan: node scripts/verify-sm-json.js [fail_atau_folder ...] [--min-questions=26] [--recommended-questions=30] [--strict-warnings]');
      process.exit(0);
    } else {
      rawPaths.push(arg);
    }
  });

  const targets = rawPaths.length > 0 ? rawPaths : [DEFAULT_DATA_DIR];
  const files = [];

  targets.forEach((target) => {
    const abs = path.resolve(target);
    if (!fs.existsSync(abs)) {
      console.error(`[FAIL] Laluan tidak ditemui: ${target}`);
      process.exitCode = 1;
      return;
    }
    const stat = fs.statSync(abs);
    if (stat.isDirectory()) {
      const entries = fs.readdirSync(abs).filter((name) => name.toLowerCase().endsWith('.json')).sort();
      entries.forEach((name) => files.push(path.join(abs, name)));
    } else {
      files.push(abs);
    }
  });

  return { files, minQuestions, recommendedQuestions, strictWarnings };
}

function main() {
  const { files, minQuestions, recommendedQuestions, strictWarnings } = resolveTargets(process.argv.slice(2));

  if (files.length === 0) {
    console.error('[FAIL] Tiada fail .json ditemui untuk disemak.');
    process.exit(1);
  }

  console.log('====================================================================');
  console.log('DigiSchool.my — Semakan Automatik JSON Sekolah Menengah');
  console.log(`Minimum: ${minQuestions} | Sasaran Expandable: ${recommendedQuestions}+ | Fail: ${files.length}`);
  console.log('====================================================================\n');

  let passCount = 0;
  let failCount = 0;
  let totalWarnings = 0;

  files.forEach((filePath) => {
    const result = verifyFile(filePath, minQuestions, recommendedQuestions);
    const effectiveFail = result.status === 'FAIL' || (strictWarnings && result.warnings.length > 0);
    const displayStatus = effectiveFail ? 'FAIL' : 'PASS';

    if (displayStatus === 'PASS') passCount++;
    else failCount++;
    totalWarnings += result.warnings.length;

    console.log(`[${displayStatus}] ${result.file}`);
    if (result.stats) {
      const s = result.stats;
      console.log(
        `  Expandable Pool: ${s.uniqueStaticPrompts}/${s.staticQuestions} statik unik + ` +
        `${s.generators} penjana (${s.generatedSlots} slot, ruang kombinasi=${s.generatorComboSpace}) = ` +
        `${s.effectivePool} kad | Subtopik=${s.subtopics} | Pendua=${s.duplicatePrompts} | ` +
        `Aras(E/M/H)=${s.difficulty.easy}/${s.difficulty.medium}/${s.difficulty.hard}`
      );
    }

    if (result.errors.length > 0) {
      console.log(`  Ralat (${result.errors.length}):`);
      result.errors.forEach((e) => console.log(`    - [ERROR] ${e}`));
    }

    if (result.warnings.length > 0) {
      console.log(`  Amaran (${result.warnings.length}):`);
      result.warnings.forEach((w) => console.log(`    - [WARN]  ${w}`));
    }

    console.log('');
  });

  console.log('--------------------------------------------------------------------');
  console.log(`KEPUTUSAN KESELURUHAN: PASS = ${passCount}, FAIL = ${failCount}, AMARAN = ${totalWarnings}`);
  console.log('--------------------------------------------------------------------');

  if (failCount > 0 || process.exitCode === 1) {
    process.exit(1);
  }
}

if (require.main === module) {
  main();
}

module.exports = { verifyFile };
