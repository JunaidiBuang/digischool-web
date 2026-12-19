#!/usr/bin/env node
/**
 * DigiSchool.my — Automated JSON Verifier for Primary School (Sekolah Rendah, Tahun 1–6) Quiz Modules
 * Zero external dependencies (uses Node.js built-in `fs` and `path` only).
 *
 * Usage:
 *   node scripts/verify-sr-json.js                       # Verify all *.json files in data-sr/
 *   node scripts/verify-sr-json.js data-sr/sample-sr.json
 *   node scripts/verify-sr-json.js data-sr/ --min-questions=26 --recommended-questions=30
 */

'use strict';

const fs = require('fs');
const path = require('path');

const DEFAULT_DATA_DIR = path.resolve(process.cwd(), 'data-sr');
const DEFAULT_MIN_QUESTIONS = 26;
const DEFAULT_RECOMMENDED_QUESTIONS = 30;
const SESSION_QUESTION_COUNT = 20;
const MAX_CARTESIAN_TRIALS = 256;

const VALID_SCRATCH_TEMPLATES = new Set([
  'bentuk-lazim',
  'tukar-unit',
  'pecahan-bar',
  'puluh-sa',
  'ratus-puluh-sa',
  'rm-sen',
  'equation'
]);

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
  if (/<script\b|<foreignObject\b|javascript:|<[^>]*\bon\w+\s*=/i.test(trimmed)) {
    return { ok: false, reason: 'SVG mengandungi tag/atribut tidak selamat (<script>, foreignObject, atau event handler)' };
  }
  // Check for unescaped ampersands (XML validity)
  if (/&(?!(?:amp|lt|gt|quot|apos|#\d+|#x[0-9a-fA-F]+);)/.test(trimmed)) {
    return { ok: false, reason: 'SVG mengandungi aksara "&" tidak di-escape (gunakan &amp;)' };
  }
  // Check for unescaped '<' or '>' inside text nodes between tags
  const textBetweenTags = trimmed.replace(/<[^>]+>/g, '\u0000').split('\u0000');
  for (let i = 0; i < textBetweenTags.length; i++) {
    if (/[<>]/.test(textBetweenTags[i])) {
      return { ok: false, reason: 'SVG mengandungi "<" atau ">" mentah dalam teks (gunakan &lt; / &gt;)' };
    }
  }
  // Basic XML tag balance check
  const stack = [];
  const tagRegex = /<\/?([a-zA-Z_][\w:.-]*)(?:\s[^>]*)?(\/?)>/g;
  let m;
  while ((m = tagRegex.exec(trimmed)) !== null) {
    const full = m[0];
    const tagName = m[1];
    const isSelfClosing = m[2] === '/';
    const isClosing = full.startsWith('</');
    if (isSelfClosing) continue;
    if (isClosing) {
      if (stack.length === 0 || stack[stack.length - 1] !== tagName) {
        return { ok: false, reason: `Tag SVG tidak seimbang: penutup </${tagName}> tidak sepadan` };
      }
      stack.pop();
    } else {
      stack.push(tagName);
    }
  }
  if (stack.length > 0) {
    return { ok: false, reason: `Tag SVG tidak ditutup: <${stack[stack.length - 1]}>` };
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

// Safe arithmetic expression parser matching quiz-engine-sr.html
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
      val = op === '*' ? val * rhs : (rhs !== 0 ? val / rhs : NaN);
    }
    return val;
  }

  function parseFactor() {
    const t = peek();
    if (t === '-') { consume(); return -parseFactor(); }
    if (t === '+') { consume(); return parseFactor(); }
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
      return Number.isNaN(num) ? NaN : num;
    }
    return NaN;
  }

  return parseExpr();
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
// Artifact, Placeholder & Answer-Leak Scanners
// ---------------------------------------------------------------------------

const ARTIFACT_ERRORS = [
  { regex: /\\n/, label: 'Aksara "\\n" mentah dikesan dalam teks (akan terpapar sebagai \\n literal)' },
  { regex: /\bundefined\b/, label: 'Nilai "undefined" tertinggal' },
  { regex: /\bNaN\b/, label: 'Nilai "NaN" tertinggal' },
  { regex: /tanpa\s+bocor\s+jawapan/i, label: 'Frasa teknikal dalaman ("tanpa bocor jawapan") terdedah kepada murid' },
  { regex: /\uFFFD/, label: 'Aksara rosak (UTF-8 replacement character) dikesan' }
];

const ARTIFACT_WARNINGS = [
  { regex: /\b(TODO|TBD|FIXME|XXX)\b/, label: 'Penanda TODO/TBD/FIXME tertinggal' },
  { regex: /\blorem\s+ipsum\b/i, label: 'Teks contoh "lorem ipsum" tertinggal' },
  { regex: /\bplaceholder\b/i, label: 'Perkataan "placeholder" tertinggal' },
  { regex: /\[insert[^\]]*\]|\<insert[^>]*\>/i, label: 'Templat "[insert ...]" tertinggal' },
  { regex: /\?\?+/, label: 'Tanda soal berganda ("??") mencurigakan' }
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
    ARTIFACT_ERRORS.forEach(({ regex, label }) => {
      if (regex.test(value)) errors.push(`${fieldPath}: ${label}`);
    });
    ARTIFACT_WARNINGS.forEach(({ regex, label }) => {
      if (regex.test(value)) warnings.push(`${fieldPath}: ${label}`);
    });
  });

  return { errors, warnings };
}

function scanDirectAnswerLeak(q, labelPrefix, correctOption) {
  const warnings = [];
  const ansBm = correctOption.bm.trim();
  const ansEn = correctOption.en.trim();
  if (ansBm.startsWith('<svg') || ansEn.startsWith('<svg')) return warnings;

  const surfaces = [
    { name: 'prompt', val: q.prompt },
    { name: 'svg', val: q.svg, isSvg: true },
    { name: 'scratchEquation', val: q.scratchEquation },
    { name: 'clue', val: q.clue }
  ];

  const allOptBm = Array.isArray(q.options) ? q.options.map((o) => (isPlainObject(o) ? String(o.bm || '').trim() : '')).filter(Boolean) : [];
  const allOptEn = Array.isArray(q.options) ? q.options.map((o) => (isPlainObject(o) ? String(o.en || '').trim() : '')).filter(Boolean) : [];

  surfaces.forEach(({ name, val, isSvg }) => {
    if (!val) return;
    ['bm', 'en'].forEach((lang) => {
      let text = '';
      if (typeof val === 'string') text = val;
      else if (isPlainObject(val) && typeof val[lang] === 'string') text = val[lang];
      if (!text) return;

      const cleanText = isSvg ? stripSvgTags(text) : text;
      const targetAns = lang === 'bm' ? ansBm : ansEn;
      const allOpts = lang === 'bm' ? allOptBm : allOptEn;

      if (/\b(jawapan\s*(tepat|betul)?|correct\s*answer|answer)\s*[:=]/i.test(cleanText)) {
        warnings.push(`${labelPrefix}.${name}.${lang}: Kemungkinan label jawapan langsung dikesan ("${cleanText.slice(0, 80)}")`);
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

// ---------------------------------------------------------------------------
// Section Validators (SR-Specific Meta + Notes + Questions + Generators)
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

  // SR-specific meta fields
  if (meta.stage !== undefined) {
    if (meta.stage !== 'tahap1' && meta.stage !== 'tahap2') {
      errors.push(`\`meta.stage\` tidak sah ("${meta.stage}"); mesti "tahap1" atau "tahap2".`);
    }
  } else {
    warnings.push('`meta.stage` tidak dinyatakan (lalai "tahap2"). Disyorkan nyatakan "tahap1" atau "tahap2".');
  }

  if (meta.gradeLevel !== undefined) {
    const gl = Number(meta.gradeLevel);
    if (!Number.isInteger(gl) || gl < 1 || gl > 6) {
      errors.push(`\`meta.gradeLevel\` tidak sah (${meta.gradeLevel}); mesti integer 1 hingga 6.`);
    } else if (meta.stage === 'tahap1' && gl > 3) {
      warnings.push(`\`meta.stage\` ialah "tahap1" tetapi \`meta.gradeLevel\` ialah Tahun ${gl} (biasanya Tahun 1–3).`);
    } else if (meta.stage === 'tahap2' && gl <= 3) {
      warnings.push(`\`meta.stage\` ialah "tahap2" tetapi \`meta.gradeLevel\` ialah Tahun ${gl} (biasanya Tahun 4–6).`);
    }
  } else {
    warnings.push('`meta.gradeLevel` (1–6) tidak dinyatakan.');
  }

  if (meta.accentColor !== undefined) {
    if (typeof meta.accentColor !== 'string' || !/^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$/.test(meta.accentColor.trim())) {
      errors.push(`\`meta.accentColor\` tidak sah ("${meta.accentColor}"); gunakan kod hex seperti "#ea580c".`);
    }
  }

  if (meta.challengeTimerSec !== undefined) {
    const sec = Number(meta.challengeTimerSec);
    if (!Number.isInteger(sec) || sec < 10 || sec > 300) {
      errors.push(`\`meta.challengeTimerSec\` tidak sah (${meta.challengeTimerSec}); mesti integer antara 10 hingga 300.`);
    }
  }

  // Notes (5 bilingual sections standard)
  const notesObj = meta.notes || meta.notaKonsep || data.notaKonsep;
  if (!notesObj || !isPlainObject(notesObj)) {
    errors.push('`meta.notes` tiada atau bukan objek.');
  } else {
    if (!getBiFields(notesObj.title).valid) {
      errors.push('`meta.notes.title` mesti mempunyai kedua-dua `bm` dan `en`.');
    }
    if (!Array.isArray(notesObj.sections) || notesObj.sections.length === 0) {
      errors.push('`meta.notes.sections` tidak boleh kosong.');
    } else {
      if (notesObj.sections.length < 5) {
        errors.push(`\`meta.notes.sections\` mesti mengandungi sekurang-kurangnya 5 bahagian dwibahasa (kini: ${notesObj.sections.length}).`);
      }
      notesObj.sections.forEach((sec, idx) => {
        const secPrefix = `meta.notes.sections[${idx}]`;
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
                errors.push(`${secPrefix}.${nKey}.${lang}: Mengandungi "\\n" mentah.`);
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
  }

  return { errors, warnings };
}

function validateLongDivisionSvgAndSteps(mObj, mKey, qLabel) {
  const errors = [];
  const warnings = [];
  const mTitle = getBiFields(mObj.title);
  const isLongDivMethod = /bahagi panjang|long division/i.test(`${mTitle.bm} ${mTitle.en}`);

  mObj.steps.forEach((step, sIdx) => {
    if (!isPlainObject(step)) return;
    const sLabel = `${qLabel}.methods.${mKey}.steps[${sIdx}]`;
    const bmSvg = isPlainObject(step.svg) && typeof step.svg.bm === 'string' ? step.svg.bm : '';
    const enSvg = isPlainObject(step.svg) && typeof step.svg.en === 'string' ? step.svg.en : '';
    const hasDivRoof = /<path[^>]*d="M\s*[\d.]+\s+[\d.]+\s+Q[^"]*L\s*[\d.]+\s+[\d.]+"/.test(bmSvg) ||
      /<path[^>]*d="M\s*[\d.]+\s+[\d.]+\s+H\s*[\d.]+"/.test(bmSvg);

    if (!isLongDivMethod && !hasDivRoof) return;

    // Inspect divisor in SVG to avoid false positives if divisor >= 1000
    let divisorNum = 0;
    const divMatch = bmSvg.match(/<text[^>]*\by="(?:9[0-9]|10[0-9])"[^>]*text-anchor="end"[^>]*>(\d+)<\/text>/);
    if (divMatch) divisorNum = parseInt(divMatch[1], 10) || 0;

    // (a) Block subtraction in step prose or SVG text (e.g. - 30000, - 60 000)
    if (divisorNum < 1000) {
      const textSurfaces = [
        { name: 'bm', val: String(step.bm || '') },
        { name: 'en', val: String(step.en || '') },
        { name: 'svg.bm', val: stripSvgTags(bmSvg) },
        { name: 'svg.en', val: stripSvgTags(enSvg) }
      ];
      textSurfaces.forEach(({ name, val }) => {
        const mBlock = val.match(/(?:^|[\s(])[−\-]\s*([1-9]\d{0,2}(?:\s?000){1,2}|[1-9]\d{3,})\b/);
        if (mBlock) {
          const digitsOnly = mBlock[1].replace(/\s+/g, '');
          if (digitsOnly.length >= 4 && Number(digitsOnly) >= 1000) {
            errors.push(`${sLabel}.${name}: Kaedah tolak blok nilai penuh ("${mBlock[0].trim()}") dikesan pada bahagi panjang; gunakan tolak separa digit demi digit KSSR.`);
          }
        }
      });

      // Also check SVG subtraction rows made of individual <text> digits on the same y coordinate
      if (hasDivRoof && bmSvg) {
        const textNodes = [];
        const nodeRe = /<text\b([^>]*)>([^<]*)<\/text>/g;
        let nm;
        while ((nm = nodeRe.exec(bmSvg)) !== null) {
          const attrs = nm[1];
          const content = nm[2].trim();
          const xM = attrs.match(/\bx="([\d.]+)"/);
          const yM = attrs.match(/\by="([\d.]+)"/);
          if (xM && yM) {
            textNodes.push({ x: parseFloat(xM[1]), y: parseFloat(yM[1]), content, attrs });
          }
        }
        const byY = new Map();
        textNodes.forEach((n) => {
          if (n.x >= 235) return; // left panel only
          const yKey = Math.round(n.y);
          if (!byY.has(yKey)) byY.set(yKey, []);
          byY.get(yKey).push(n);
        });
        byY.forEach((row) => {
          row.sort((a, b) => a.x - b.x);
          const joined = row.map((r) => r.content).join('');
          const rowBlock = joined.match(/^[−\-]([1-9]\d{3,})$/);
          if (rowBlock && Number(rowBlock[1]) >= 1000) {
            errors.push(`${sLabel}.svg.bm: Baris tolak blok nilai penuh ("${joined}") dikesan dalam rajah bahagi panjang.`);
          }
        });
      }
    }

    // (b) Centered <text text-anchor="middle"> for partial quotients above division roof
    if (hasDivRoof && bmSvg) {
      const qNodeRe = /<text\b([^>]*)>([^<]*)<\/text>/g;
      let qm;
      let warnedLegacyAnchor = false;
      while ((qm = qNodeRe.exec(bmSvg)) !== null) {
        const attrs = qm[1];
        const content = qm[2].trim();
        if (!/text-anchor="middle"/i.test(attrs)) continue;
        const xM = attrs.match(/\bx="([\d.]+)"/);
        const yM = attrs.match(/\by="([\d.]+)"/);
        if (!xM || !yM) continue;
        const xVal = parseFloat(xM[1]);
        const yVal = parseFloat(yM[1]);
        if (xVal < 235 && yVal > 38 && yVal < 85 && /^\d[\d\s]*$/.test(content)) {
          const compactDigits = content.replace(/\s+/g, '');
          if (compactDigits.length >= 2) {
            errors.push(`${sLabel}.svg.bm: Penggunaan satu elemen <text text-anchor="middle"> berpusat untuk hasil bahagi separa ("${content}") yang tidak dipetakan pada grid lajur.`);
          } else if (!warnedLegacyAnchor) {
            warnedLegacyAnchor = true;
            warnings.push(`${sLabel}.svg.bm: Digit hasil bahagi menggunakan text-anchor="middle"; disyorkan guna grid lajur tetap dengan text-anchor="end".`);
          }
        }
      }
    }
  });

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
    // Masterplan v4.2: benarkan 4 hingga 6+ langkah dinamik bagi Bentuk Lazim berbilang digit
    if (!Array.isArray(mObj.steps) || mObj.steps.length < 4) {
      errors.push(`${qLabel}.methods.${mKey}.steps: Wajib mempunyai sekurang-kurangnya 4 langkah baby steps (4–6+ langkah bagi Bentuk Lazim; kini: ${Array.isArray(mObj.steps) ? mObj.steps.length : 0}).`);
      return;
    }
    mObj.steps.forEach((step, sIdx) => {
      const sLabel = `${qLabel}.methods.${mKey}.steps[${sIdx}]`;
      if (!isPlainObject(step)) {
        errors.push(`${sLabel}: Langkah mesti berbentuk objek \`{ bm, en, svg }\`.`);
        return;
      }
      if (!getBiFields(step).valid) {
        errors.push(`${sLabel}: Teks langkah mesti mengandungi \`bm\` dan \`en\`.`);
      }
      if (!isPlainObject(step.svg)) {
        errors.push(`${sLabel}.svg: Wajib menyediakan objek \`svg: { bm, en }\`.`);
      } else {
        ['bm', 'en'].forEach((lang) => {
          if (!isNonEmptyString(step.svg[lang])) {
            errors.push(`${sLabel}.svg.${lang}: SVG langkah wajib disediakan dan tidak boleh kosong.`);
          } else {
            const chk = validateSvgMarkup(step.svg[lang]);
            if (!chk.ok) errors.push(`${sLabel}.svg.${lang}: ${chk.reason}`);
          }
        });
      }
    });

    const divChecks = validateLongDivisionSvgAndSteps(mObj, mKey, qLabel);
    errors.push(...divChecks.errors);
    warnings.push(...divChecks.warnings);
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

function validateQuestionCard(q, idx, { isGenerated = false, prefixOverride = null, isBasicOpsModule = false, isCoreArithModule = false } = {}) {
  const errors = [];
  const warnings = [];
  const qId = isNonEmptyString(q && q.id) ? q.id.trim() : `#${idx + 1}`;
  const qLabel = prefixOverride || `questions[${idx}] (${qId})`;

  if (!isPlainObject(q)) {
    errors.push(`${qLabel}: Kad soalan mesti berbentuk objek.`);
    return { errors, warnings, rawPromptBm: '', promptBm: '', promptEn: '', id: qId, difficulty: 'medium', answerIndex: -1 };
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

  // Optional SR fields validation
  if (q.clue !== undefined && q.clue !== null) {
    const clueBi = getBiFields(q.clue);
    if (!clueBi.valid) {
      errors.push(`${qLabel}.clue: Jika disediakan, mesti mengandungi \`bm\` dan \`en\` tidak kosong.`);
    } else {
      // (1) Detect leaked equations / '=' / ready-made inverse pairs or operation conversions inside clue
      if (clueBi.bm.includes('=') || clueBi.en.includes('=')) {
        errors.push(`${qLabel}.clue: Dikesan tanda "=" (kebocoran persamaan/operasi siap) dalam medan \`clue\`. Gunakan klu permulaan ringkas tanpa "=".`);
      }
      if (/songsang\s+[+−\-]\s*\d|inverse\s+(of\s+)?[+−\-]\s*\d/i.test(clueBi.bm) || /songsang\s+[+−\-]\s*\d|inverse\s+(of\s+)?[+−\-]\s*\d/i.test(clueBi.en)) {
        errors.push(`${qLabel}.clue: Dikesan pasangan songsangan operasi siap dalam medan \`clue\`.`);
      }
      if (/\bmaka\b[^.!?]*\d+\s*[×÷]\s*\d+|\bso\b[^.!?]*\d+\s*[×÷]\s*\d+/i.test(clueBi.bm) || /\bso\b[^.!?]*\d+\s*[×÷]\s*\d+/i.test(clueBi.en)) {
        errors.push(`${qLabel}.clue: Dikesan penukaran operasi siap dalam medan \`clue\`.`);
      }
    }
  }

  if (q.scratchTemplate !== undefined && q.scratchTemplate !== null && q.scratchTemplate !== '') {
    const tpl = String(q.scratchTemplate).trim().toLowerCase();
    if (!VALID_SCRATCH_TEMPLATES.has(tpl)) {
      errors.push(`${qLabel}.scratchTemplate: Nilai "${q.scratchTemplate}" tidak disokong. Pilihan sah: ${Array.from(VALID_SCRATCH_TEMPLATES).join(', ')}.`);
    }
  }

  if (q.challengePriority !== undefined && q.challengePriority !== null) {
    const validStr = typeof q.challengePriority === 'string' && ['low', 'normal', 'high', 'rendah', 'tinggi'].includes(q.challengePriority.trim().toLowerCase());
    const validNum = typeof q.challengePriority === 'number' && !Number.isNaN(q.challengePriority) && q.challengePriority >= 0 && q.challengePriority <= 2;
    if (!validStr && !validNum) {
      errors.push(`${qLabel}.challengePriority: Nilai tidak sah ("${q.challengePriority}"); gunakan nombor 0–2 atau "low"/"normal"/"high".`);
    }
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
  let validAnswerIndex = -1;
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
        // Validate inline SVG options if present
        if (optBi.bm.startsWith('<svg')) {
          const chk = validateSvgMarkup(optBi.bm);
          if (!chk.ok) errors.push(`${qLabel}.options[${oIdx}].bm: ${chk.reason}`);
        }
        if (optBi.en.startsWith('<svg')) {
          const chk = validateSvgMarkup(optBi.en);
          if (!chk.ok) errors.push(`${qLabel}.options[${oIdx}].en: ${chk.reason}`);
        }
        const bmNorm = normalizeText(optBi.bm);
        const enNorm = normalizeText(optBi.en);
        if (bmSet.has(bmNorm)) {
          errors.push(`${qLabel}.options[${oIdx}]: Pilihan BM pendua dikesan ("${optBi.bm.slice(0, 50)}").`);
        }
        if (enSet.has(enNorm)) {
          errors.push(`${qLabel}.options[${oIdx}]: Pilihan EN pendua dikesan ("${optBi.en.slice(0, 50)}").`);
        }
        bmSet.add(bmNorm);
        enSet.add(enNorm);
      }
      parsedOptions.push(optBi);
    });

    if (typeof q.answerIndex !== 'number' || !Number.isInteger(q.answerIndex) || q.answerIndex < 0 || q.answerIndex >= 4) {
      errors.push(`${qLabel}.answerIndex: Mesti integer dalam julat 0 hingga 3 (kini: ${q.answerIndex}).`);
    } else {
      validAnswerIndex = q.answerIndex;
      correctOption = parsedOptions[q.answerIndex];
    }
  }

  const methodRes = validateMethodObject(q.methods, qLabel);
  errors.push(...methodRes.errors);
  warnings.push(...methodRes.warnings);

  // (2) Detect strategy/working leaks on question visual card SVG (not Correction Modal)
  const qSvgBm = isPlainObject(q.svg) && typeof q.svg.bm === 'string' ? q.svg.bm : (typeof q.svg === 'string' ? q.svg : '');
  const qSvgEn = isPlainObject(q.svg) && typeof q.svg.en === 'string' ? q.svg.en : '';
  const qSvgTextBm = stripSvgTags(qSvgBm);
  const qSvgTextEn = stripSvgTags(qSvgEn);
  if (/\bUndur\s*:|\bSongsang\b|\bSongsangkan\b|\bOperasi\s+Songsang\b/i.test(qSvgTextBm) || /\bReverse\s*:|\bInvert\w*/i.test(qSvgTextEn)) {
    errors.push(`${qLabel}.svg: Kebocoran kata kunci strategi/jalan kerja ("Undur:" / "Songsang" / "Reverse:" / "Invert") dikesan pada kad visual soalan.`);
  }
  if (/=\s*[a-z]\b|\b[a-z]\s*=\s*(?:Jumlah|Total|[\d\s]+)\s*[+−\-×÷]/i.test(qSvgTextBm) || /=\s*[a-z]\b|\b[a-z]\s*=\s*(?:Jumlah|Total|[\d\s]+)\s*[+−\-×÷]/i.test(qSvgTextEn)) {
    errors.push(`${qLabel}.svg: Kebocoran persamaan siap disusun semula (cth. "= m" atau "k = ...") dikesan pada kad visual soalan.`);
  }

  // (3) Detect fake STRATEGI KBAT / KBAT labels on routine calculation cards
  const isRoutineCalcPrompt = /^(Hitung|Cari hasil|Cari beza|Cari jumlah|Cari nilai|Apakah nombor yang perlu diisi|Diberi\s+[a-z]\s*[+−\-]|Calculate|Find the value|Find the sum|Find the difference|What number goes)\b/i.test(prompt.bm) ||
    /^(Calculate|Find the value|Find the sum|Find the difference|What number)\b/i.test(prompt.en);
  if (/STRATEGI\s+KBAT/i.test(qSvgBm) || /HOTS\s+STRATEGY/i.test(qSvgEn)) {
    errors.push(`${qLabel}.svg: Label palsu "STRATEGI KBAT" / "HOTS STRATEGY" dikesan pada kad visual soalan.`);
  }
  if (isRoutineCalcPrompt) {
    if (/\(KBAT\)/i.test(qSvgBm) || /\(HOTS\)/i.test(qSvgEn)) {
      errors.push(`${qLabel}.svg: Label "(KBAT)" / "(HOTS)" tidak sesuai pada soalan pengiraan rutin.`);
    }
    const clueBm = isPlainObject(q.clue) ? String(q.clue.bm || '') : '';
    const clueEn = isPlainObject(q.clue) ? String(q.clue.en || '') : '';
    if (/STRATEGI\s+KBAT|\bKBAT\b/i.test(clueBm) || /HOTS\s+STRATEGY|\bHOTS\b/i.test(clueEn)) {
      warnings.push(`${qLabel}.clue: Label KBAT/HOTS tidak sesuai pada soalan pengiraan rutin.`);
    }
  }

  // (4) Detect informal textbook slang abbreviations like 6k, 1k, 10k, 14.5k
  const allCardStrings = [];
  collectStrings(q, qLabel, allCardStrings);
  allCardStrings.forEach(({ path: sp, value: sv }) => {
    const cleanText = sv.startsWith('<svg') ? stripSvgTags(sv) : sv;
    const slangMatch = cleanText.match(/\b\d+(?:\.\d+)?k\b/);
    if (slangMatch) {
      errors.push(`${sp}: Singkatan tidak formal "${slangMatch[0]}" dikesan; tulis nilai penuh (cth. "6 000" atau "6 ribu").`);
    }
  });

  // (5) Enforce Bentuk Lazim / Bahagi Panjang & reject old 162px 2-box templates on methods.m1 for core arithmetic modules
  const enforceBentukLazim = isBasicOpsModule || isCoreArithModule;
  if (enforceBentukLazim && isPlainObject(q.methods) && isPlainObject(q.methods.m1)) {
    const isConceptualNoCalc = /tanpa mengira bentuk lazim|keluarga fakta|^diberi\s+[\d\s]+[+−\-×÷]|apakah anu dalam situasi|ayat matematik manakah/i.test(prompt.bm);
    if (!isConceptualNoCalc) {
      const m1Title = getBiFields(q.methods.m1.title);
      const m2Title = isPlainObject(q.methods.m2) ? getBiFields(q.methods.m2.title) : { bm: '', en: '' };
      const hasBentukLazimM1 = /bentuk lazim|bahagi panjang/i.test(m1Title.bm) || /vertical form|long division/i.test(m1Title.en);
      const hasBentukLazimM2 = /bentuk lazim|bahagi panjang/i.test(m2Title.bm) || /vertical form|long division/i.test(m2Title.en);
      if (!hasBentukLazimM1) {
        errors.push(`${qLabel}.methods.m1: Modul operasi/anu wajib menggunakan Bentuk Lazim / Bahagi Panjang sebagai Kaedah 1 (kini: "${m1Title.bm}").`);
      }
      if (!hasBentukLazimM1 && !hasBentukLazimM2) {
        errors.push(`${qLabel}.methods: Kedua-dua Kaedah 1 dan Kaedah 2 tiada Bentuk Lazim.`);
      }
      const m1Steps = Array.isArray(q.methods.m1.steps) ? q.methods.m1.steps : [];
      m1Steps.forEach((st, sIdx) => {
        const sBm = isPlainObject(st && st.svg) && typeof st.svg.bm === 'string' ? st.svg.bm : '';
        if (/viewBox="0 0 440 162"/i.test(sBm)) {
          errors.push(`${qLabel}.methods.m1.steps[${sIdx}].svg: Masih menggunakan templat kotak mendatar lama (440x162); gunakan rajah Bentuk Lazim menegak.`);
        }
      });
    }
  }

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
    difficulty: diff,
    answerIndex: validAnswerIndex
  };
}

// ---------------------------------------------------------------------------
// Cartesian Product Generator Validator
// ---------------------------------------------------------------------------

function buildParamValueList(spec) {
  if (!isPlainObject(spec)) return [spec];
  if (spec.type === 'int') {
    const lo = Math.ceil(Number(spec.min != null ? spec.min : 1));
    const hi = Math.floor(Number(spec.max != null ? spec.max : 10));
    const vals = [];
    for (let v = lo; v <= hi; v++) vals.push(v);
    return vals.length > 0 ? vals : [lo];
  }
  if (spec.type === 'pick' && Array.isArray(spec.values) && spec.values.length > 0) {
    return spec.values.slice();
  }
  return [spec.value != null ? spec.value : 0];
}

function buildCartesianEnvs(params) {
  const keys = Object.keys(params);
  const indepKeys = keys.filter((k) => !isPlainObject(params[k]) || typeof params[k].expr !== 'string');
  const domains = indepKeys.map((k) => {
    const allVals = buildParamValueList(params[k]);
    // Sample evenly if domain is huge so total Cartesian product stays bounded
    if (allVals.length > 8) {
      return [allVals[0], allVals[Math.floor(allVals.length / 3)], allVals[Math.floor((2 * allVals.length) / 3)], allVals[allVals.length - 1]];
    }
    return allVals;
  });

  const combos = [];
  function dfs(idx, cur) {
    if (combos.length >= MAX_CARTESIAN_TRIALS) return;
    if (idx === indepKeys.length) {
      combos.push({ ...cur });
      return;
    }
    const k = indepKeys[idx];
    const dom = domains[idx];
    for (let i = 0; i < dom.length; i++) {
      cur[k] = dom[i];
      dfs(idx + 1, cur);
      if (combos.length >= MAX_CARTESIAN_TRIALS) return;
    }
  }
  dfs(0, {});

  // Now evaluate every combination strictly in Object.keys order (matching quiz-engine-sr.html)
  return combos.map((baseVals) => {
    const env = {};
    keys.forEach((k) => {
      const spec = params[k];
      if (isPlainObject(spec) && typeof spec.expr === 'string') {
        env[k] = evalSafeMathExpr(spec.expr, env);
      } else {
        env[k] = baseVals[k];
      }
    });
    return env;
  });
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

function validateGenerator(gen, gIdx, { isBasicOpsModule = false, isCoreArithModule = false } = {}) {
  const errors = [];
  const warnings = [];
  const gId = isNonEmptyString(gen && gen.id) ? gen.id.trim() : `gen-${gIdx}`;
  const gLabel = `generators[${gIdx}] (${gId})`;

  if (!isPlainObject(gen)) {
    errors.push(`${gLabel}: Penjana mesti berbentuk objek.`);
    return { errors, warnings, count: 0, id: gId, comboCapacity: 0 };
  }

  const count = Math.max(1, Math.min(20, parseInt(gen.count || 1, 10) || 1));

  if (!isPlainObject(gen.params) || Object.keys(gen.params).length === 0) {
    errors.push(`${gLabel}: Penjana wajib mempunyai objek \`params\` dengan sekurang-kurangnya 1 parameter variasi.`);
    return { errors, warnings, count, id: gId, comboCapacity: 0 };
  }

  const artRes = scanArtifacts(gen, gLabel, { allowTemplates: true });
  errors.push(...artRes.errors);
  warnings.push(...artRes.warnings);

  // Check Object.keys dependency ordering in gen.params
  const paramKeysOrdered = Object.keys(gen.params);
  const declaredSoFar = new Set();
  paramKeysOrdered.forEach((pKey) => {
    const spec = gen.params[pKey];
    if (isPlainObject(spec) && typeof spec.expr === 'string') {
      const refs = spec.expr.match(/\b[a-zA-Z_][a-zA-Z0-9_]*\b/g) || [];
      refs.forEach((ref) => {
        if (!declaredSoFar.has(ref) && paramKeysOrdered.includes(ref)) {
          errors.push(`${gLabel}.params.${pKey}: Ungkapan merujuk parameter "${ref}" sebelum "${ref}" ditakrifkan mengikut urutan Object.keys.`);
        }
      });
    }
    declaredSoFar.add(pKey);
  });

  // Check template variable references
  const strings = [];
  collectStrings(gen, gLabel, strings);
  const paramKeys = Object.keys(gen.params);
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

  // Check Object.keys dependency order strictly
  const seenParams = new Set();
  paramKeys.forEach((k) => {
    const spec = gen.params[k];
    if (isPlainObject(spec) && typeof spec.expr === 'string') {
      const deps = spec.expr.match(/[a-zA-Z_][a-zA-Z0-9_]*/g) || [];
      deps.forEach((dep) => {
        if (paramKeys.includes(dep) && !seenParams.has(dep)) {
          errors.push(
            `${gLabel}.params.${k}: Ungkapan "${spec.expr}" merujuk \`${dep}\` yang ditakrifkan selepasnya. Susun kunci \`params\` mengikut urutan kebergantungan Object.keys.`
          );
        }
      });
    }
    seenParams.add(k);
  });

  // Capacity check
  const comboCapacity = estimateGeneratorCapacity(gen.params);
  if (comboCapacity < count) {
    errors.push(`${gLabel}: Ruang kombinasi parameter (${comboCapacity}) lebih kecil daripada \`count\` (${count}).`);
  }

  // Cartesian product exhaustive check (0 NaN, 0 undefined, 0 option collisions)
  const cartesianEnvs = buildCartesianEnvs(gen.params);
  let nanReported = false;
  let collisionReported = false;
  const generatedPromptSamples = new Set();

  cartesianEnvs.forEach((env, tIdx) => {
    if (!nanReported) {
      for (let kIdx = 0; kIdx < paramKeys.length; kIdx++) {
        const k = paramKeys[kIdx];
        const v = env[k];
        if (v === undefined || (typeof v === 'number' && Number.isNaN(v))) {
          nanReported = true;
          errors.push(`${gLabel}: Kombinasi Cartesian #${tIdx + 1} menghasilkan nilai tidak sah (${k}=${v}).`);
          break;
        }
      }
    }

    const opts = interpolateTemplate(gen.options, env);
    if (Array.isArray(opts) && opts.length === 4 && !collisionReported) {
      const bmSet = new Set(opts.map((o) => normalizeText(o && o.bm)));
      const enSet = new Set(opts.map((o) => normalizeText(o && o.en)));
      if (bmSet.size !== 4 || enSet.size !== 4) {
        collisionReported = true;
        errors.push(
          `${gLabel}: Pertembungan pilihan jawapan pada kombinasi Cartesian #${tIdx + 1} (${JSON.stringify(env)}): [${opts.map((o) => (o && o.bm) || '').join(', ')}].`
        );
      }
    }

    const pOut = interpolateTemplate(gen.prompt, env);
    if (isPlainObject(pOut) && pOut.bm) {
      generatedPromptSamples.add(normalizeText(pOut.bm));
    }

    // Full structural card check on midpoint Cartesian sample
    if (tIdx === Math.floor(cartesianEnvs.length / 2)) {
      const sampleCard = {
        id: `${gId}-sample`,
        subtopic_id: gen.subtopic_id,
        subtopic_label: gen.subtopic_label,
        difficulty: gen.difficulty,
        clue: gen.clue ? interpolateTemplate(gen.clue, env) : undefined,
        scratchTemplate: gen.scratchTemplate,
        scratchEquation: gen.scratchEquation ? interpolateTemplate(gen.scratchEquation, env) : undefined,
        challengePriority: gen.challengePriority,
        prompt: pOut,
        svg: interpolateTemplate(gen.svg, env),
        options: opts,
        answerIndex: gen.answerIndex != null ? gen.answerIndex : 0,
        explain: interpolateTemplate(gen.explain, env),
        methods: interpolateTemplate(gen.methods, env)
      };
      const cardRes = validateQuestionCard(sampleCard, gIdx, {
        isGenerated: false,
        prefixOverride: `${gLabel} (sampel Cartesian)`,
        isBasicOpsModule,
        isCoreArithModule
      });
      errors.push(...cardRes.errors);
      warnings.push(...cardRes.warnings);
    }
  });

  if (count > 1 && generatedPromptSamples.size < Math.min(2, count)) {
    warnings.push(`${gLabel}: Variasi \`prompt\` terhasil tidak berubah merentasi nilai parameter berbeza.`);
  }

  return { errors, warnings, count, id: gId, comboCapacity, cartesianChecked: cartesianEnvs.length };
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
    return { file: relPath, status: 'FAIL', stats: null, errors: [`Gagal membaca fail: ${err.message}`], warnings: [] };
  }

  if (raw.charCodeAt(0) === 0xFEFF) {
    warnings.push('Fail mempunyai UTF-8 BOM; disyorkan simpan sebagai UTF-8 tanpa BOM.');
    raw = raw.slice(1);
  }

  let data;
  try {
    data = JSON.parse(raw);
  } catch (err) {
    return { file: relPath, status: 'FAIL', stats: null, errors: [`Format JSON tidak sah: ${err.message}`], warnings };
  }

  if (!isPlainObject(data)) {
    return { file: relPath, status: 'FAIL', stats: null, errors: ['Akar JSON mesti berbentuk objek `{ ... }`.'], warnings };
  }

  // 1. Meta & Nota Konsep
  const metaRes = validateMetaAndNotes(data);
  errors.push(...metaRes.errors);
  warnings.push(...metaRes.warnings);

  const metaArt = scanArtifacts(data.meta, 'meta', { allowTemplates: false });
  errors.push(...metaArt.errors);
  warnings.push(...metaArt.warnings);

  // 2. Questions
  const staticQuestions = Array.isArray(data.questions) ? data.questions : [];
  const generators = Array.isArray(data.generators) ? data.generators : [];

  if (staticQuestions.length === 0 && generators.length === 0) {
    errors.push('Tiada tatasusunan `questions` atau `generators` yang sah ditemui.');
  }

  const seenIds = new Map();
  const seenPromptsBm = new Map();
  const seenPromptsEn = new Map();
  const subtopicLabels = new Map();
  const diffCounts = { easy: 0, medium: 0, hard: 0 };
  const answerIndexCounts = [0, 0, 0, 0];
  let duplicateCount = 0;

  const metaIdStr = isPlainObject(data.meta) ? `${data.meta.id || ''} ${getBiFields(data.meta.title).bm} ${getBiFields(data.meta.chapterTitle).bm}` : '';
  const isBasicOpsModule = /operasi[- ]?asas|basic[- ]?operations/i.test(`${relPath} ${metaIdStr}`);
  const isCoreArithModule = isBasicOpsModule || /operasi[- ]?bergabung|anu|mixed[- ]?operations|unknown/i.test(`${relPath} ${metaIdStr}`);

  staticQuestions.forEach((q, idx) => {
    const res = validateQuestionCard(q, idx, { isBasicOpsModule, isCoreArithModule });
    errors.push(...res.errors);
    warnings.push(...res.warnings);

    if (res.difficulty === 'easy') diffCounts.easy++;
    else if (res.difficulty === 'hard') diffCounts.hard++;
    else diffCounts.medium++;

    if (res.answerIndex >= 0 && res.answerIndex < 4) {
      answerIndexCounts[res.answerIndex]++;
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
        warnings.push(`questions[${idx}] (${res.id}): \`subtopic_label\` bagi \`${res.subtopicId}\` tidak konsisten.`);
      } else {
        subtopicLabels.set(res.subtopicId, currSig);
      }
    }
  });

  // Check answerIndex balance across static bank
  if (staticQuestions.length >= 12) {
    const maxCount = Math.max(...answerIndexCounts);
    if (maxCount / staticQuestions.length > 0.65) {
      warnings.push(
        `Taburan \`answerIndex\` dalam data statik agak berat sebelah [${answerIndexCounts.join('/')}]. Enjin tetap mengocok pilihan semasa sesi.`
      );
    }
  }

  // 3. Generators
  let generatedSlotCount = 0;
  let totalGeneratorComboSpace = 0;
  let totalCartesianTrials = 0;
  generators.forEach((gen, gIdx) => {
    const gRes = validateGenerator(gen, gIdx, { isBasicOpsModule, isCoreArithModule });
    errors.push(...gRes.errors);
    warnings.push(...gRes.warnings);
    generatedSlotCount += gRes.count;
    totalGeneratorComboSpace += (gRes.comboCapacity || 0);
    totalCartesianTrials += (gRes.cartesianChecked || 0);
    if (gRes.id) {
      if (seenIds.has(gRes.id)) {
        errors.push(`generators[${gIdx}]: ID pendua "${gRes.id}".`);
      } else {
        seenIds.set(gRes.id, `generators[${gIdx}]`);
      }
    }
  });

  // 4. Capacity checks
  const uniqueStaticCount = seenPromptsBm.size || staticQuestions.length;
  const totalEffectivePool = uniqueStaticCount + generatedSlotCount;

  if (totalEffectivePool < minQuestions) {
    errors.push(
      `Expandable Set: Bilangan soalan unik terlalu kecil (${uniqueStaticCount} statik + ${generatedSlotCount} slot penjana = ${totalEffectivePool}); minimum ${minQuestions} kad diperlukan untuk sesi ${SESSION_QUESTION_COUNT} soalan.`
    );
  } else if (totalEffectivePool < recommendedQuestions) {
    warnings.push(
      `Expandable Set: Jumlah pool ${totalEffectivePool} kad melepasi minimum (${minQuestions}) tetapi di bawah sasaran optimum ${recommendedQuestions}+ kad.`
    );
  }

  return {
    file: relPath,
    status: errors.length === 0 ? 'PASS' : 'FAIL',
    stats: {
      stage: data.meta && data.meta.stage ? data.meta.stage : 'tahap2',
      gradeLevel: data.meta && data.meta.gradeLevel != null ? data.meta.gradeLevel : null,
      staticQuestions: staticQuestions.length,
      uniqueStaticPrompts: uniqueStaticCount,
      duplicatePrompts: duplicateCount,
      generators: generators.length,
      generatedSlots: generatedSlotCount,
      generatorComboSpace: totalGeneratorComboSpace,
      cartesianTrials: totalCartesianTrials,
      effectivePool: totalEffectivePool,
      subtopics: subtopicLabels.size,
      answerIndexCounts,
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
      console.log('Penggunaan: node scripts/verify-sr-json.js [fail_atau_folder ...] [--min-questions=26] [--recommended-questions=30] [--strict-warnings]');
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
  console.log('DigiSchool.my — Semakan Automatik JSON Sekolah Rendah (Tahun 1–6)');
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
        `  SR Meta: stage=${s.stage}, Tahun=${s.gradeLevel || '-'} | ` +
        `Pool: ${s.uniqueStaticPrompts}/${s.staticQuestions} statik + ${s.generators} penjana (${s.generatedSlots} slot, Cartesian=${s.cartesianTrials}) = ${s.effectivePool} kad | ` +
        `Subtopik=${s.subtopics} | AnsIdx=[${s.answerIndexCounts.join('/')}] | Aras(E/M/H)=${s.difficulty.easy}/${s.difficulty.medium}/${s.difficulty.hard}`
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
