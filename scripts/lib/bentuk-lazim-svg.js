'use strict';

/**
 * DigiSchool.my — Deterministic Bentuk Lazim SVG Grid Builder (Masterplan v4.2)
 * Supports: 'add', 'sub', 'mul', 'div'
 * Fixed monospace column grid (JetBrains Mono) with text-anchor="end" per digit,
 * KSSR digit-by-digit long division (explicit middle zero, partial subtraction),
 * and dynamic Kotak SVG Besar viewBox height (220..280).
 */

function escXml(str) {
  return String(str == null ? '' : str)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function formatNumSpaced(n) {
  const s = String(Math.trunc(Math.abs(Number(n) || 0)));
  return s.replace(/\B(?=(\d{3})+(?!\d))/g, ' ');
}

function placeNameBm(idxFromRight) {
  const names = ['Sa', 'Puluh', 'Ratus', 'Ribu', 'Puluh Ribu', 'Ratus Ribu', 'Juta'];
  return names[idxFromRight] || `Lajur ${idxFromRight + 1}`;
}

function placeNameEn(idxFromRight) {
  const names = ['Ones', 'Tens', 'Hundreds', 'Thousands', 'Ten Thousands', 'Hundred Thousands', 'Millions'];
  return names[idxFromRight] || `Column ${idxFromRight + 1}`;
}

function placeShortBm(idxFromRight) {
  const names = ['S', 'Pu', 'Ra', 'R', 'PuR', 'RaR', 'J'];
  return names[idxFromRight] || '';
}

function placeShortEn(idxFromRight) {
  const names = ['O', 'T', 'H', 'Th', 'TTh', 'HTh', 'M'];
  return names[idxFromRight] || '';
}

function computeColX(numCols, rightEdgeX, dx) {
  const cols = [];
  for (let i = 0; i < numCols; i++) {
    cols.push(rightEdgeX - (numCols - 1 - i) * dx);
  }
  return cols;
}

function buildFrameSvg({
  height,
  stepIdx,
  totalSteps,
  lang,
  leftItems,
  rightTitle,
  rightLines,
  isFinal
}) {
  const isBM = lang === 'bm';
  const badgeText = isBM
    ? `KAEDAH 1 • LANGKAH ${stepIdx + 1}/${totalSteps}`
    : `METHOD 1 • STEP ${stepIdx + 1}/${totalSteps}`;

  const panelH = height - 48;
  const rightFill = isFinal ? '#065f46' : '#1e293b';
  const rightStroke = isFinal ? '#34d399' : '#38bdf8';
  const rightStrokeW = isFinal ? '1.5' : '1.3';

  const parts = [
    `<svg viewBox="0 0 440 ${height}" xmlns="http://www.w3.org/2000/svg" style="width:100%;max-width:440px;height:auto;">`,
    `<rect x="4" y="4" width="432" height="${height - 8}" rx="12" fill="#0f172a"/>`,
    `<rect x="14" y="10" width="198" height="22" rx="6" fill="#1e293b" stroke="#334155" stroke-width="1"/>`,
    `<text x="113" y="25" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="10" font-weight="700" fill="#f8fafc">${escXml(badgeText)}</text>`,
    `<rect x="14" y="38" width="218" height="${panelH}" rx="10" fill="#111c33" stroke="#233554" stroke-width="1.2"/>`,
    ...leftItems,
    `<rect x="240" y="38" width="186" height="${panelH}" rx="10" fill="${rightFill}" stroke="${rightStroke}" stroke-width="${rightStrokeW}"/>`
  ];

  if (isFinal) {
    const midY = Math.round(38 + panelH / 2);
    parts.push(`<text x="333" y="${midY - 26}" text-anchor="middle" font-family="Plus Jakarta Sans, sans-serif" font-size="11" font-weight="700" fill="#a7f3d0">${escXml(rightTitle)}</text>`);
    parts.push(`<text x="333" y="${midY + 6}" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="19" font-weight="800" fill="#ffffff">${escXml(rightLines[0] || '')}</text>`);
    if (rightLines[1]) {
      parts.push(`<text x="333" y="${midY + 30}" text-anchor="middle" font-family="Plus Jakarta Sans, sans-serif" font-size="10" font-weight="700" fill="#d1fae5">${escXml(rightLines[1])}</text>`);
    }
  } else {
    parts.push(`<text x="333" y="64" text-anchor="middle" font-family="Plus Jakarta Sans, sans-serif" font-size="11" font-weight="800" fill="#fbbf24">${escXml(rightTitle)}</text>`);
    parts.push(`<line x1="252" y1="74" x2="414" y2="74" stroke="#334155" stroke-width="1"/>`);
    const lineStartY = 98;
    const lineGap = 23;
    rightLines.forEach((line, idx) => {
      const fill = idx === rightLines.length - 1 && rightLines.length >= 3 ? '#fde68a' : '#e2e8f0';
      parts.push(`<text x="333" y="${lineStartY + idx * lineGap}" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="11" font-weight="700" fill="${fill}">${escXml(line)}</text>`);
    });
  }

  parts.push('</svg>');
  return parts.join('');
}

function svgTextEnd(x, y, text, { size = 18, weight = 700, fill = '#f8fafc', family = 'JetBrains Mono, monospace' } = {}) {
  return `<text x="${x}" y="${y}" text-anchor="end" font-family="${family}" font-size="${size}" font-weight="${weight}" fill="${fill}">${escXml(text)}</text>`;
}

// ---------------------------------------------------------------------------
// 1. Long Division (Bahagi Panjang KSSR Digit demi Digit)
// ---------------------------------------------------------------------------
function buildDivMethod(dividend, divisor) {
  const nVal = Math.trunc(Number(dividend));
  const dVal = Math.trunc(Number(divisor));
  if (!(nVal >= 0 && dVal > 0)) throw new Error('Invalid division operands');

  const nStr = String(nVal);
  const numCols = nStr.length;
  const dx = numCols >= 6 ? 19 : 20;
  const colX = computeColX(numCols, 214, dx);
  const roofStartX = colX[0] - 20;
  const divisorX = roofStartX - 10;

  // Build KSSR digit-by-digit subtraction stages
  const stages = [];
  let idx = 0;
  let curr = Number(nStr[0]);
  while (curr < dVal && idx + 1 < numCols) {
    idx++;
    curr = curr * 10 + Number(nStr[idx]);
  }

  const quotientDigits = Array(numCols).fill('');
  let safety = 0;
  while (idx < numCols && safety++ < 12) {
    const qDigit = Math.floor(curr / dVal);
    const prod = qDigit * dVal;
    const rem = curr - prod;
    const hasNext = idx + 1 < numCols;
    const nextDigit = hasNext ? Number(nStr[idx + 1]) : null;
    const nextCurr = hasNext ? rem * 10 + nextDigit : null;
    const isMiddleZero = qDigit === 0;

    quotientDigits[idx] = String(qDigit);
    stages.push({
      col: idx,
      curr,
      qDigit,
      prod,
      rem,
      hasNext,
      nextDigit,
      nextCol: hasNext ? idx + 1 : -1,
      nextCurr,
      isMiddleZero
    });

    idx++;
    if (hasNext) curr = nextCurr;
  }

  const finalQuotient = Math.floor(nVal / dVal);
  const finalRem = nVal % dVal;
  const totalSteps = stages.length + 1;
  const numLevels = stages.length;

  // Dynamic Kotak SVG Besar height (220..280)
  let roofY = 72;
  let quotY = 65;
  let divY = 94;
  let firstSubY = 114;
  let levelStepY = 40;
  if (numLevels >= 5) {
    roofY = 68;
    quotY = 61;
    divY = 88;
    firstSubY = 106;
    levelStepY = 34;
  }
  const bottomY = firstSubY + (numLevels - 1) * levelStepY + 22;
  const height = Math.max(220, Math.min(280, bottomY + 20));

  const renderDivSvg = (activeStepIdx, lang) => {
    const isBM = lang === 'bm';
    const isFinal = activeStepIdx === totalSteps - 1;
    const maxStageIdx = isFinal ? stages.length - 1 : activeStepIdx;
    const left = [];

    // Divisor & roof
    left.push(svgTextEnd(divisorX, divY, String(dVal), { size: 18, weight: 800, fill: '#38bdf8' }));
    left.push(`<path d="M ${roofStartX - 4} ${divY + 6} Q ${roofStartX + 4} ${divY - 8} ${roofStartX} ${roofY} L ${colX[numCols - 1] + 6} ${roofY}" fill="none" stroke="#94a3b8" stroke-width="2.2" stroke-linecap="round"/>`);

    // Dividend digits (strictly mapped on colX[c], text-anchor="end")
    for (let c = 0; c < numCols; c++) {
      left.push(svgTextEnd(colX[c], divY, nStr[c], { size: 18, weight: 700, fill: '#f8fafc' }));
    }

    // Quotient digits revealed up to maxStageIdx
    for (let s = 0; s <= maxStageIdx; s++) {
      const st = stages[s];
      const c = st.col;
      const isCurrentStep = !isFinal && s === activeStepIdx;

      if (isFinal) {
        left.push(`<rect x="${colX[c] - 14}" y="${quotY - 15}" width="17" height="19" rx="4" fill="#065f46" stroke="#34d399" stroke-width="1"/>`);
        left.push(svgTextEnd(colX[c], quotY, String(st.qDigit), { size: 17, weight: 800, fill: '#34d399' }));
      } else if (isCurrentStep || st.isMiddleZero) {
        const boxFill = isCurrentStep ? '#b45309' : '#78350f';
        const boxStroke = '#fbbf24';
        left.push(`<rect x="${colX[c] - 14}" y="${quotY - 15}" width="17" height="19" rx="4" fill="${boxFill}" stroke="${boxStroke}" stroke-width="1.2"/>`);
        left.push(svgTextEnd(colX[c], quotY, String(st.qDigit), { size: 17, weight: 800, fill: '#fef3c7' }));
      } else {
        left.push(svgTextEnd(colX[c], quotY, String(st.qDigit), { size: 17, weight: 800, fill: '#e2e8f0' }));
      }
    }

    if (isFinal) {
      left.push(`<text x="${colX[numCols - 1] + 13}" y="${quotY}" text-anchor="middle" font-family="Plus Jakarta Sans, sans-serif" font-size="13" font-weight="800" fill="#34d399">✓</text>`);
    }

    // Subtraction levels revealed up to maxStageIdx
    for (let s = 0; s <= maxStageIdx; s++) {
      const st = stages[s];
      const isCurr = !isFinal && s === activeStepIdx;
      const subY = firstSubY + s * levelStepY;
      const lineY = subY + 6;
      const remY = subY + 22;

      const prodStr = String(st.prod);
      const startCol = st.col - prodStr.length + 1;
      const subColor = isCurr ? '#fb7185' : '#cbd5e1';

      left.push(svgTextEnd(colX[startCol] - 13, subY, '−', { size: 14, weight: 700, fill: subColor }));
      for (let k = 0; k < prodStr.length; k++) {
        left.push(svgTextEnd(colX[startCol + k], subY, prodStr[k], { size: 16, weight: 700, fill: subColor }));
      }

      const lineLeft = Math.min(colX[startCol] - 20, colX[st.col] - 16);
      const lineRight = colX[st.hasNext ? st.nextCol : st.col] + 5;
      left.push(`<line x1="${lineLeft}" y1="${lineY}" x2="${lineRight}" y2="${lineY}" stroke="#64748b" stroke-width="1.5"/>`);

      const remStr = String(st.rem);
      const remStartCol = st.col - remStr.length + 1;
      const remFill = (isFinal && s === stages.length - 1)
        ? (st.rem === 0 ? '#34d399' : '#fbbf24')
        : (isCurr ? '#f8fafc' : '#94a3b8');

      for (let k = 0; k < remStr.length; k++) {
        left.push(svgTextEnd(colX[remStartCol + k], remY, remStr[k], { size: 16, weight: 800, fill: remFill }));
      }

      if (st.hasNext) {
        const downFill = isCurr ? '#38bdf8' : '#64748b';
        left.push(svgTextEnd(colX[st.nextCol], remY, String(st.nextDigit), { size: 16, weight: 800, fill: downFill }));
        if (isCurr) {
          left.push(`<text x="${colX[st.nextCol] + 8}" y="${remY - 10}" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="10" font-weight="800" fill="#38bdf8">↓</text>`);
        }
      }
    }

    // Right panel explanation
    let rightTitle = '';
    let rightLines = [];
    if (isFinal) {
      rightTitle = isBM ? 'Jawapan Akhir' : 'Final Answer';
      const ansText = finalRem === 0
        ? `${formatNumSpaced(finalQuotient)} ✓`
        : `${formatNumSpaced(finalQuotient)} ${isBM ? 'baki' : 'rem.'} ${finalRem}`;
      const checkText = finalRem === 0
        ? `${isBM ? 'Semak' : 'Check'}: ${formatNumSpaced(finalQuotient)} × ${dVal} = ${formatNumSpaced(nVal)}`
        : `${formatNumSpaced(finalQuotient)} × ${dVal} + ${finalRem} = ${formatNumSpaced(nVal)}`;
      rightLines = [ansText, checkText];
    } else {
      const st = stages[activeStepIdx];
      const idxRight = numCols - 1 - st.col;
      const pName = isBM ? placeNameBm(idxRight) : placeNameEn(idxRight);
      if (st.isMiddleZero) {
        rightTitle = isBM ? `${pName} (Sifar Tengah)` : `${pName} (Middle Zero)`;
        rightLines = [
          `${st.curr} < ${dVal}`,
          `${st.curr} ÷ ${dVal} = 0`,
          isBM ? 'WAJIB tulis 0 di atas!' : 'MUST write 0 above!',
          st.hasNext ? (isBM ? `Turun ${st.nextDigit} → ${st.nextCurr}` : `Bring down ${st.nextDigit} → ${st.nextCurr}`) : ''
        ].filter(Boolean);
      } else {
        rightTitle = isBM ? `Lajur ${pName}` : `${pName} Column`;
        rightLines = [
          `${st.curr} ÷ ${dVal} = ${st.qDigit}`,
          `${st.curr} − ${st.prod} = ${st.rem}`,
          st.hasNext
            ? (isBM ? `Turun ${st.nextDigit} → ${st.nextCurr}` : `Bring down ${st.nextDigit} → ${st.nextCurr}`)
            : (st.rem === 0 ? (isBM ? 'Baki 0 (Selesai)' : 'Remainder 0 (Done)') : (isBM ? `Baki akhir = ${st.rem}` : `Final rem. = ${st.rem}`))
        ];
      }
    }

    return buildFrameSvg({
      height,
      stepIdx: activeStepIdx,
      totalSteps,
      lang,
      leftItems: left,
      rightTitle,
      rightLines,
      isFinal
    });
  };

  // Build step texts & SVGs
  const steps = stages.map((st, sIdx) => {
    const idxRight = numCols - 1 - st.col;
    const pBm = placeNameBm(idxRight);
    const pEn = placeNameEn(idxRight);
    let bm = '';
    let en = '';

    if (st.isMiddleZero) {
      const nextPartBm = st.hasNext ? ` Kemudian turunkan digit ${st.nextDigit} menjadi ${st.nextCurr}.` : '';
      const nextPartEn = st.hasNext ? ` Then bring down digit ${st.nextDigit} to form ${st.nextCurr}.` : '';
      bm = `Langkah ${sIdx + 1}: Pada lajur ${pBm}, ${st.curr} < ${dVal}, maka ${st.curr} ÷ ${dVal} = 0. Wajib tulis 0 di atas bumbung lajur ${pBm} (${st.curr} − 0 = ${st.rem}).${nextPartBm}`;
      en = `Step ${sIdx + 1}: In the ${pEn} column, ${st.curr} < ${dVal}, so ${st.curr} ÷ ${dVal} = 0. Write 0 on the roof above ${pEn} (${st.curr} − 0 = ${st.rem}).${nextPartEn}`;
    } else {
      const nextPartBm = st.hasNext ? ` Turunkan digit ${st.nextDigit} menjadi ${st.nextCurr}.` : (st.rem === 0 ? ' Baki ialah 0.' : ` Baki akhir ialah ${st.rem}.`);
      const nextPartEn = st.hasNext ? ` Bring down digit ${st.nextDigit} to make ${st.nextCurr}.` : (st.rem === 0 ? ' Remainder is 0.' : ` Final remainder is ${st.rem}.`);
      bm = `Langkah ${sIdx + 1}: Bahagi ${st.curr} ÷ ${dVal} = ${st.qDigit}. Tulis ${st.qDigit} di atas bumbung lajur ${pBm}, kemudian tolak ${st.curr} − ${st.prod} = ${st.rem}.${nextPartBm}`;
      en = `Step ${sIdx + 1}: Divide ${st.curr} ÷ ${dVal} = ${st.qDigit}. Write ${st.qDigit} above the ${pEn} column, then subtract ${st.curr} − ${st.prod} = ${st.rem}.${nextPartEn}`;
    }

    return {
      bm,
      en,
      svg: {
        bm: renderDivSvg(sIdx, 'bm'),
        en: renderDivSvg(sIdx, 'en')
      }
    };
  });

  const finalAnsBm = finalRem === 0
    ? `${formatNumSpaced(finalQuotient)}`
    : `${formatNumSpaced(finalQuotient)} baki ${finalRem}`;
  const finalAnsEn = finalRem === 0
    ? `${formatNumSpaced(finalQuotient)}`
    : `${formatNumSpaced(finalQuotient)} remainder ${finalRem}`;

  steps.push({
    bm: `Langkah ${totalSteps}: Semua digit telah diturunkan. Hasil bahagi bagi ${formatNumSpaced(nVal)} ÷ ${dVal} ialah ${finalAnsBm}.`,
    en: `Step ${totalSteps}: All digits have been brought down. The quotient of ${formatNumSpaced(nVal)} ÷ ${dVal} is ${finalAnsEn}.`,
    svg: {
      bm: renderDivSvg(totalSteps - 1, 'bm'),
      en: renderDivSvg(totalSteps - 1, 'en')
    }
  });

  return {
    title: { bm: 'Kaedah 1: Bahagi Panjang Bentuk Lazim', en: 'Method 1: Long Division (Vertical Form)' },
    steps
  };
}

// ---------------------------------------------------------------------------
// 2. Addition (Tambah Bentuk Lazim — Kanan ke Kiri +1 Bawa Atas)
// ---------------------------------------------------------------------------
function buildAddMethod(operands) {
  const nums = (Array.isArray(operands) ? operands : []).map((x) => Math.trunc(Number(x)));
  if (nums.length < 2) throw new Error('Addition requires at least 2 operands');

  const total = nums.reduce((acc, v) => acc + v, 0);
  const totalStr = String(total);
  const numCols = Math.max(totalStr.length, ...nums.map((v) => String(v).length));
  const dx = numCols >= 6 ? 19 : 21;
  const colX = computeColX(numCols, 212, dx);
  const opX = colX[0] - 18;

  const paddedRows = nums.map((v) => String(v).padStart(numCols, ' '));
  const carries = Array(numCols).fill(0);
  const sumDigits = Array(numCols).fill(0);
  const colStages = [];

  for (let c = numCols - 1; c >= 0; c--) {
    const incomingCarry = carries[c];
    const colVals = paddedRows.map((row) => (row[c] === ' ' ? 0 : Number(row[c])));
    const colSum = colVals.reduce((a, b) => a + b, 0) + incomingCarry;
    const writeDigit = colSum % 10;
    const carryOut = Math.floor(colSum / 10);
    sumDigits[c] = writeDigit;
    if (c > 0 && carryOut > 0) carries[c - 1] = carryOut;

    colStages.push({
      col: c,
      idxRight: numCols - 1 - c,
      incomingCarry,
      colVals,
      colSum,
      writeDigit,
      carryOut
    });
  }

  const totalSteps = colStages.length + 1;
  const rowGap = nums.length >= 3 ? 23 : 26;
  const headerY = 58;
  const carryY = 74;
  const firstNumY = 96;
  const lineY = firstNumY + (nums.length - 1) * rowGap + 11;
  const sumY = lineY + 24;
  const height = Math.max(220, Math.min(280, sumY + 34));

  const renderAddSvg = (activeStepIdx, lang) => {
    const isBM = lang === 'bm';
    const isFinal = activeStepIdx === totalSteps - 1;
    const maxStage = isFinal ? colStages.length - 1 : activeStepIdx;
    const activeCol = isFinal ? -1 : colStages[activeStepIdx].col;
    const left = [];

    if (!isFinal && activeCol >= 0) {
      left.push(`<rect x="${colX[activeCol] - 15}" y="44" width="18" height="${sumY - 34}" rx="5" fill="#1e3a8a" opacity="0.42"/>`);
    }

    // Place-value column headers
    for (let c = 0; c < numCols; c++) {
      const idxR = numCols - 1 - c;
      const label = isBM ? placeShortBm(idxR) : placeShortEn(idxR);
      left.push(`<text x="${colX[c] - 5}" y="${headerY}" text-anchor="middle" font-family="Plus Jakarta Sans, sans-serif" font-size="9" font-weight="700" fill="#64748b">${escXml(label)}</text>`);
    }

    // Carry row above numbers (revealed as stages progress)
    for (let s = 0; s <= maxStage; s++) {
      const st = colStages[s];
      if (st.carryOut > 0 && st.col > 0) {
        const targetCol = st.col - 1;
        const isFresh = !isFinal && s === activeStepIdx;
        const cFill = isFresh ? '#fbbf24' : '#94a3b8';
        left.push(svgTextEnd(colX[targetCol], carryY, `+${st.carryOut}`, { size: 11, weight: 800, fill: cFill }));
      }
    }

    // Operands
    paddedRows.forEach((row, rIdx) => {
      const y = firstNumY + rIdx * rowGap;
      const isLast = rIdx === paddedRows.length - 1;
      if (isLast) {
        left.push(svgTextEnd(opX, y, '+', { size: 18, weight: 800, fill: '#38bdf8' }));
      }
      for (let c = 0; c < numCols; c++) {
        if (row[c] !== ' ') {
          const fill = isLast ? '#38bdf8' : '#f8fafc';
          left.push(svgTextEnd(colX[c], y, row[c], { size: 19, weight: 700, fill }));
        }
      }
    });

    left.push(`<line x1="${opX - 10}" y1="${lineY}" x2="${colX[numCols - 1] + 6}" y2="${lineY}" stroke="#94a3b8" stroke-width="2"/>`);

    // Sum digits
    for (let s = 0; s <= maxStage; s++) {
      const st = colStages[s];
      const isCurr = !isFinal && s === activeStepIdx;
      const fill = isFinal ? '#34d399' : (isCurr ? '#fbbf24' : '#e2e8f0');
      left.push(svgTextEnd(colX[st.col], sumY, String(st.writeDigit), { size: 19, weight: 800, fill }));
    }

    let rightTitle = '';
    let rightLines = [];
    if (isFinal) {
      rightTitle = isBM ? 'Jawapan Akhir' : 'Final Answer';
      rightLines = [`${formatNumSpaced(total)} ✓`, nums.map(formatNumSpaced).join(' + ')];
    } else {
      const st = colStages[activeStepIdx];
      const pName = isBM ? placeNameBm(st.idxRight) : placeNameEn(st.idxRight);
      rightTitle = isBM ? `Lajur ${pName}` : `${pName} Column`;
      const terms = [];
      if (st.incomingCarry > 0) terms.push(String(st.incomingCarry));
      st.colVals.forEach((v, rIdx) => {
        if (paddedRows[rIdx][st.col] !== ' ') terms.push(String(v));
      });
      rightLines = [
        `${terms.join(' + ')} = ${st.colSum}`,
        isBM ? `Tulis ${st.writeDigit}` : `Write ${st.writeDigit}`,
        st.carryOut > 0
          ? (isBM ? `Bawa +${st.carryOut} ke ${placeNameBm(st.idxRight + 1)}` : `Carry +${st.carryOut} to ${placeNameEn(st.idxRight + 1)}`)
          : (isBM ? 'Tiada bawaan' : 'No carry')
      ];
    }

    return buildFrameSvg({
      height,
      stepIdx: activeStepIdx,
      totalSteps,
      lang,
      leftItems: left,
      rightTitle,
      rightLines,
      isFinal
    });
  };

  const steps = colStages.map((st, sIdx) => {
    const pBm = placeNameBm(st.idxRight);
    const pEn = placeNameEn(st.idxRight);
    const terms = [];
    if (st.incomingCarry > 0) terms.push(String(st.incomingCarry));
    st.colVals.forEach((v, rIdx) => {
      if (paddedRows[rIdx][st.col] !== ' ') terms.push(String(v));
    });
    const expr = terms.join(' + ');
    const carryBm = st.carryOut > 0 ? ` (tulis ${st.writeDigit}, kumpul semula +${st.carryOut} ke ${placeNameBm(st.idxRight + 1)})` : '';
    const carryEn = st.carryOut > 0 ? ` (write ${st.writeDigit}, regroup +${st.carryOut} to ${placeNameEn(st.idxRight + 1)})` : '';
    return {
      bm: `Langkah ${sIdx + 1}: Tambah lajur ${pBm}: ${expr} = ${st.colSum}${carryBm}.`,
      en: `Step ${sIdx + 1}: Add the ${pEn} column: ${expr} = ${st.colSum}${carryEn}.`,
      svg: { bm: renderAddSvg(sIdx, 'bm'), en: renderAddSvg(sIdx, 'en') }
    };
  });

  steps.push({
    bm: `Langkah ${totalSteps}: Semua lajur selesai ditambah. Hasil tambah bagi ${nums.map(formatNumSpaced).join(' + ')} ialah ${formatNumSpaced(total)}.`,
    en: `Step ${totalSteps}: All columns are added. The sum of ${nums.map(formatNumSpaced).join(' + ')} is ${formatNumSpaced(total)}.`,
    svg: { bm: renderAddSvg(totalSteps - 1, 'bm'), en: renderAddSvg(totalSteps - 1, 'en') }
  });

  return {
    title: { bm: 'Kaedah 1: Bentuk Lazim', en: 'Method 1: Vertical Form' },
    steps
  };
}

// ---------------------------------------------------------------------------
// 3. Subtraction (Tolak Bentuk Lazim — Kanan ke Kiri + Pinjam Berantai)
// ---------------------------------------------------------------------------
function buildSubMethod(minuend, subtrahend) {
  const topVal = Math.trunc(Number(minuend));
  const botVal = Math.trunc(Number(subtrahend));
  if (topVal < botVal) throw new Error('Subtraction minuend must be >= subtrahend');

  const diff = topVal - botVal;
  const topStrRaw = String(topVal);
  const botStrRaw = String(botVal);
  const numCols = Math.max(topStrRaw.length, botStrRaw.length);
  const dx = numCols >= 6 ? 19 : 21;
  const colX = computeColX(numCols, 212, dx);
  const opX = colX[0] - 18;

  const topPadded = topStrRaw.padStart(numCols, ' ');
  const botPadded = botStrRaw.padStart(numCols, ' ');

  const workingTop = topPadded.split('').map((ch) => (ch === ' ' ? 0 : Number(ch)));
  const colStages = [];

  for (let c = numCols - 1; c >= 0; c--) {
    let borrowedFromCol = -1;
    const changes = [];
    if (workingTop[c] < (botPadded[c] === ' ' ? 0 : Number(botPadded[c]))) {
      let src = c - 1;
      while (src >= 0 && workingTop[src] === 0) src--;
      if (src >= 0) {
        borrowedFromCol = src;
        workingTop[src] -= 1;
        changes.push({ col: src, val: workingTop[src] });
        for (let k = src + 1; k < c; k++) {
          workingTop[k] += 9;
          changes.push({ col: k, val: workingTop[k] });
        }
        workingTop[c] += 10;
        changes.push({ col: c, val: workingTop[c] });
      }
    }

    const topUsed = workingTop[c];
    const botUsed = botPadded[c] === ' ' ? 0 : Number(botPadded[c]);
    const resDigit = topUsed - botUsed;

    colStages.push({
      col: c,
      idxRight: numCols - 1 - c,
      borrowedFromCol,
      changes,
      topUsed,
      botUsed,
      resDigit,
      snapshotWorking: workingTop.slice()
    });
  }

  const totalSteps = colStages.length + 1;
  const headerY = 56;
  const borrowY = 76;
  const topY = 102;
  const botY = 130;
  const lineY = 142;
  const resY = 170;
  const height = 224;

  const renderSubSvg = (activeStepIdx, lang) => {
    const isBM = lang === 'bm';
    const isFinal = activeStepIdx === totalSteps - 1;
    const maxStage = isFinal ? colStages.length - 1 : activeStepIdx;
    const activeCol = isFinal ? -1 : colStages[activeStepIdx].col;
    const left = [];

    if (!isFinal && activeCol >= 0) {
      left.push(`<rect x="${colX[activeCol] - 15}" y="44" width="18" height="136" rx="5" fill="#1e3a8a" opacity="0.42"/>`);
    }

    // Place value headers
    for (let c = 0; c < numCols; c++) {
      const idxR = numCols - 1 - c;
      const label = isBM ? placeShortBm(idxR) : placeShortEn(idxR);
      left.push(`<text x="${colX[c] - 5}" y="${headerY}" text-anchor="middle" font-family="Plus Jakarta Sans, sans-serif" font-size="9" font-weight="700" fill="#64748b">${escXml(label)}</text>`);
    }

    // Determine which columns have been crossed/modified up to maxStage
    const modValue = Array(numCols).fill(null);
    const freshCols = new Set();
    for (let s = 0; s <= maxStage; s++) {
      colStages[s].changes.forEach((chg) => {
        modValue[chg.col] = chg.val;
        if (!isFinal && s === activeStepIdx) freshCols.add(chg.col);
      });
    }

    // Top digits + borrow slashes + updated numbers
    for (let c = 0; c < numCols; c++) {
      if (topPadded[c] === ' ') continue;
      const isMod = modValue[c] !== null;
      const origFill = isMod ? '#64748b' : '#f8fafc';
      left.push(svgTextEnd(colX[c], topY, topPadded[c], { size: 19, weight: 700, fill: origFill }));
      if (isMod) {
        left.push(`<line x1="${colX[c] - 12}" y1="${topY - 2}" x2="${colX[c] + 1}" y2="${topY - 14}" stroke="#fb7185" stroke-width="1.8"/>`);
        const bFill = freshCols.has(c) ? '#fbbf24' : '#94a3b8';
        left.push(svgTextEnd(colX[c], borrowY, String(modValue[c]), { size: 11.5, weight: 800, fill: bFill }));
      }
    }

    // Minus sign & bottom digits
    left.push(svgTextEnd(opX, botY, '−', { size: 18, weight: 800, fill: '#fb7185' }));
    for (let c = 0; c < numCols; c++) {
      if (botPadded[c] !== ' ') {
        left.push(svgTextEnd(colX[c], botY, botPadded[c], { size: 19, weight: 700, fill: '#38bdf8' }));
      }
    }

    left.push(`<line x1="${opX - 10}" y1="${lineY}" x2="${colX[numCols - 1] + 6}" y2="${lineY}" stroke="#94a3b8" stroke-width="2"/>`);

    // Result digits
    for (let s = 0; s <= maxStage; s++) {
      const st = colStages[s];
      const isCurr = !isFinal && s === activeStepIdx;
      const fill = isFinal ? '#34d399' : (isCurr ? '#fbbf24' : '#e2e8f0');
      left.push(svgTextEnd(colX[st.col], resY, String(st.resDigit), { size: 19, weight: 800, fill }));
    }

    let rightTitle = '';
    let rightLines = [];
    if (isFinal) {
      rightTitle = isBM ? 'Jawapan Akhir' : 'Final Answer';
      rightLines = [`${formatNumSpaced(diff)} ✓`, `${formatNumSpaced(topVal)} − ${formatNumSpaced(botVal)}`];
    } else {
      const st = colStages[activeStepIdx];
      const pName = isBM ? placeNameBm(st.idxRight) : placeNameEn(st.idxRight);
      const hasBorrow = st.borrowedFromCol >= 0;
      rightTitle = isBM ? `Lajur ${pName}${hasBorrow ? ' (Pinjam)' : ''}` : `${pName}${hasBorrow ? ' (Borrow)' : ''}`;
      if (hasBorrow) {
        const srcName = isBM ? placeNameBm(numCols - 1 - st.borrowedFromCol) : placeNameEn(numCols - 1 - st.borrowedFromCol);
        rightLines = [
          isBM ? `Pinjam 1 drpd ${srcName}` : `Borrow 1 from ${srcName}`,
          `${st.topUsed} − ${st.botUsed} = ${st.resDigit}`,
          isBM ? `Tulis ${st.resDigit} di ${pName}` : `Write ${st.resDigit} in ${pName}`
        ];
      } else {
        rightLines = [
          `${st.topUsed} − ${st.botUsed} = ${st.resDigit}`,
          isBM ? `Tulis ${st.resDigit} di ${pName}` : `Write ${st.resDigit} in ${pName}`
        ];
      }
    }

    return buildFrameSvg({
      height,
      stepIdx: activeStepIdx,
      totalSteps,
      lang,
      leftItems: left,
      rightTitle,
      rightLines,
      isFinal
    });
  };

  const steps = colStages.map((st, sIdx) => {
    const pBm = placeNameBm(st.idxRight);
    const pEn = placeNameEn(st.idxRight);
    if (st.borrowedFromCol >= 0) {
      const srcBm = placeNameBm(numCols - 1 - st.borrowedFromCol);
      const srcEn = placeNameEn(numCols - 1 - st.borrowedFromCol);
      return {
        bm: `Langkah ${sIdx + 1}: Lajur ${pBm} tidak cukup ditolak; pinjam 1 daripada lajur ${srcBm} sehingga menjadi ${st.topUsed}. Maka ${st.topUsed} − ${st.botUsed} = ${st.resDigit}.`,
        en: `Step ${sIdx + 1}: The ${pEn} column is too small; borrow 1 from ${srcEn} so it becomes ${st.topUsed}. Then ${st.topUsed} − ${st.botUsed} = ${st.resDigit}.`,
        svg: { bm: renderSubSvg(sIdx, 'bm'), en: renderSubSvg(sIdx, 'en') }
      };
    }
    return {
      bm: `Langkah ${sIdx + 1}: Tolak lajur ${pBm}: ${st.topUsed} − ${st.botUsed} = ${st.resDigit}.`,
      en: `Step ${sIdx + 1}: Subtract the ${pEn} column: ${st.topUsed} − ${st.botUsed} = ${st.resDigit}.`,
      svg: { bm: renderSubSvg(sIdx, 'bm'), en: renderSubSvg(sIdx, 'en') }
    };
  });

  steps.push({
    bm: `Langkah ${totalSteps}: Semua lajur selesai ditolak. Hasil tolak ${formatNumSpaced(topVal)} − ${formatNumSpaced(botVal)} ialah ${formatNumSpaced(diff)}.`,
    en: `Step ${totalSteps}: All columns are subtracted. ${formatNumSpaced(topVal)} − ${formatNumSpaced(botVal)} equals ${formatNumSpaced(diff)}.`,
    svg: { bm: renderSubSvg(totalSteps - 1, 'bm'), en: renderSubSvg(totalSteps - 1, 'en') }
  });

  return {
    title: { bm: 'Kaedah 1: Bentuk Lazim', en: 'Method 1: Vertical Form' },
    steps
  };
}

// ---------------------------------------------------------------------------
// 4. Multiplication (Darab Bentuk Lazim — 1-Digit & 2-Digit)
// ---------------------------------------------------------------------------
function buildMulMethod(multiplicand, multiplier) {
  const aVal = Math.trunc(Number(multiplicand));
  const bVal = Math.trunc(Number(multiplier));
  if (aVal < 0 || bVal < 0) throw new Error('Multiplication operands must be non-negative');

  const prodTotal = aVal * bVal;
  const aStr = String(aVal);
  const bStr = String(bVal);
  const prodStr = String(prodTotal);
  const numCols = Math.max(prodStr.length, aStr.length, bStr.length);
  const dx = numCols >= 6 ? 19 : 21;
  const colX = computeColX(numCols, 212, dx);
  const opX = colX[0] - 18;
  const aPadded = aStr.padStart(numCols, ' ');
  const bPadded = bStr.padStart(numCols, ' ');

  // Branch 1: 1-digit multiplier -> digit-by-digit right-to-left + final check
  if (bStr.length === 1) {
    const k = Number(bStr);
    const carries = Array(numCols).fill(0);
    const colStages = [];

    for (let idx = aStr.length - 1; idx >= 0; idx--) {
      const c = numCols - aStr.length + idx;
      const digit = Number(aStr[idx]);
      const incoming = carries[c];
      const raw = digit * k + incoming;
      const writeDigit = raw % 10;
      const carryOut = Math.floor(raw / 10);
      const isLeftmostWithOverflow = idx === 0 && carryOut > 0 && c > 0;
      if (carryOut > 0 && c > 0 && idx > 0) carries[c - 1] = carryOut;

      colStages.push({
        col: c,
        idxRight: numCols - 1 - c,
        digit,
        incoming,
        raw,
        writeDigit,
        carryOut,
        isLeftmostWithOverflow
      });
    }

    const totalSteps = colStages.length + 1;
    const headerY = 56;
    const carryY = 74;
    const topY = 98;
    const botY = 126;
    const lineY = 138;
    const resY = 166;
    const height = 220;

    const renderMul1Svg = (activeStepIdx, lang) => {
      const isBM = lang === 'bm';
      const isFinal = activeStepIdx === totalSteps - 1;
      const maxStage = isFinal ? colStages.length - 1 : activeStepIdx;
      const activeCol = isFinal ? -1 : colStages[activeStepIdx].col;
      const left = [];

      if (!isFinal && activeCol >= 0) {
        left.push(`<rect x="${colX[activeCol] - 15}" y="44" width="18" height="132" rx="5" fill="#1e3a8a" opacity="0.42"/>`);
      }

      for (let c = 0; c < numCols; c++) {
        const idxR = numCols - 1 - c;
        const label = isBM ? placeShortBm(idxR) : placeShortEn(idxR);
        left.push(`<text x="${colX[c] - 5}" y="${headerY}" text-anchor="middle" font-family="Plus Jakarta Sans, sans-serif" font-size="9" font-weight="700" fill="#64748b">${escXml(label)}</text>`);
      }

      for (let s = 0; s <= maxStage; s++) {
        const st = colStages[s];
        if (st.carryOut > 0 && !st.isLeftmostWithOverflow && st.col > 0) {
          const isFresh = !isFinal && s === activeStepIdx;
          left.push(svgTextEnd(colX[st.col - 1], carryY, `+${st.carryOut}`, { size: 11, weight: 800, fill: isFresh ? '#fbbf24' : '#94a3b8' }));
        }
      }

      for (let c = 0; c < numCols; c++) {
        if (aPadded[c] !== ' ') left.push(svgTextEnd(colX[c], topY, aPadded[c], { size: 19, weight: 700, fill: '#f8fafc' }));
      }
      left.push(svgTextEnd(opX, botY, '×', { size: 18, weight: 800, fill: '#38bdf8' }));
      left.push(svgTextEnd(colX[numCols - 1], botY, bStr, { size: 19, weight: 800, fill: '#38bdf8' }));
      left.push(`<line x1="${opX - 10}" y1="${lineY}" x2="${colX[numCols - 1] + 6}" y2="${lineY}" stroke="#94a3b8" stroke-width="2"/>`);

      for (let s = 0; s <= maxStage; s++) {
        const st = colStages[s];
        const isCurr = !isFinal && s === activeStepIdx;
        const fill = isFinal ? '#34d399' : (isCurr ? '#fbbf24' : '#e2e8f0');
        left.push(svgTextEnd(colX[st.col], resY, String(st.writeDigit), { size: 19, weight: 800, fill }));
        if (st.isLeftmostWithOverflow) {
          left.push(svgTextEnd(colX[st.col - 1], resY, String(st.carryOut), { size: 19, weight: 800, fill }));
        }
      }

      let rightTitle = '';
      let rightLines = [];
      if (isFinal) {
        rightTitle = isBM ? 'Jawapan Akhir' : 'Final Answer';
        rightLines = [`${formatNumSpaced(prodTotal)} ✓`, `${formatNumSpaced(aVal)} × ${k}`];
      } else {
        const st = colStages[activeStepIdx];
        const pName = isBM ? placeNameBm(st.idxRight) : placeNameEn(st.idxRight);
        rightTitle = isBM ? `Lajur ${pName}` : `${pName} Column`;
        const expr = st.incoming > 0 ? `(${st.digit} × ${k}) + ${st.incoming} = ${st.raw}` : `${st.digit} × ${k} = ${st.raw}`;
        rightLines = [
          expr,
          st.isLeftmostWithOverflow
            ? (isBM ? `Tulis ${st.raw}` : `Write ${st.raw}`)
            : (isBM ? `Tulis ${st.writeDigit}` : `Write ${st.writeDigit}`),
          (!st.isLeftmostWithOverflow && st.carryOut > 0)
            ? (isBM ? `Bawa +${st.carryOut} ke ${placeNameBm(st.idxRight + 1)}` : `Carry +${st.carryOut} to ${placeNameEn(st.idxRight + 1)}`)
            : (isBM ? 'Tiada bawaan' : 'No carry')
        ];
      }

      return buildFrameSvg({
        height,
        stepIdx: activeStepIdx,
        totalSteps,
        lang,
        leftItems: left,
        rightTitle,
        rightLines,
        isFinal
      });
    };

    const steps = colStages.map((st, sIdx) => {
      const pBm = placeNameBm(st.idxRight);
      const pEn = placeNameEn(st.idxRight);
      const expr = st.incoming > 0 ? `(${st.digit} × ${k}) + ${st.incoming} = ${st.raw}` : `${st.digit} × ${k} = ${st.raw}`;
      let tailBm = '';
      let tailEn = '';
      if (st.isLeftmostWithOverflow) {
        tailBm = ` (tulis ${st.raw} terus di kiri)`;
        tailEn = ` (write ${st.raw} directly on the left)`;
      } else if (st.carryOut > 0) {
        tailBm = ` (tulis ${st.writeDigit}, kumpul +${st.carryOut} ke ${placeNameBm(st.idxRight + 1)})`;
        tailEn = ` (write ${st.writeDigit}, carry +${st.carryOut} to ${placeNameEn(st.idxRight + 1)})`;
      }
      return {
        bm: `Langkah ${sIdx + 1}: Darab lajur ${pBm}: ${expr}${tailBm}.`,
        en: `Step ${sIdx + 1}: Multiply the ${pEn} column: ${expr}${tailEn}.`,
        svg: { bm: renderMul1Svg(sIdx, 'bm'), en: renderMul1Svg(sIdx, 'en') }
      };
    });

    steps.push({
      bm: `Langkah ${totalSteps}: Semua digit selesai didarab. Hasil darab ${formatNumSpaced(aVal)} × ${k} ialah ${formatNumSpaced(prodTotal)}.`,
      en: `Step ${totalSteps}: All digits multiplied. ${formatNumSpaced(aVal)} × ${k} equals ${formatNumSpaced(prodTotal)}.`,
      svg: { bm: renderMul1Svg(totalSteps - 1, 'bm'), en: renderMul1Svg(totalSteps - 1, 'en') }
    });

    return {
      title: { bm: 'Kaedah 1: Bentuk Lazim', en: 'Method 1: Vertical Form' },
      steps
    };
  }

  // Branch 2: 2-digit multiplier -> partial products aligned on fixed colX
  const ones = bVal % 10;
  const tens = Math.floor(bVal / 10);
  const pp1 = aVal * ones;
  const pp2 = aVal * tens * 10;
  const pp1Str = String(pp1).padStart(numCols, ' ');
  const pp2Str = String(pp2).padStart(numCols, ' ');
  const totalSteps = 4;
  const height = 246;

  const renderMul2Svg = (activeStepIdx, lang) => {
    const isBM = lang === 'bm';
    const isFinal = activeStepIdx === 3;
    const left = [];

    for (let c = 0; c < numCols; c++) {
      const idxR = numCols - 1 - c;
      const label = isBM ? placeShortBm(idxR) : placeShortEn(idxR);
      left.push(`<text x="${colX[c] - 5}" y="52" text-anchor="middle" font-family="Plus Jakarta Sans, sans-serif" font-size="9" font-weight="700" fill="#64748b">${escXml(label)}</text>`);
    }

    for (let c = 0; c < numCols; c++) {
      if (aPadded[c] !== ' ') left.push(svgTextEnd(colX[c], 76, aPadded[c], { size: 18, weight: 700, fill: '#f8fafc' }));
    }
    left.push(svgTextEnd(opX, 100, '×', { size: 17, weight: 800, fill: '#38bdf8' }));
    for (let c = 0; c < numCols; c++) {
      if (bPadded[c] !== ' ') left.push(svgTextEnd(colX[c], 100, bPadded[c], { size: 18, weight: 800, fill: '#38bdf8' }));
    }
    left.push(`<line x1="${opX - 10}" y1="110" x2="${colX[numCols - 1] + 6}" y2="110" stroke="#94a3b8" stroke-width="1.8"/>`);

    // Row 1: pp1
    const pp1Fill = activeStepIdx === 0 ? '#fbbf24' : '#e2e8f0';
    for (let c = 0; c < numCols; c++) {
      if (pp1Str[c] !== ' ') left.push(svgTextEnd(colX[c], 134, pp1Str[c], { size: 18, weight: 800, fill: pp1Fill }));
    }

    // Row 2: pp2
    if (activeStepIdx >= 1) {
      left.push(svgTextEnd(opX, 160, '+', { size: 16, weight: 800, fill: '#94a3b8' }));
      for (let c = 0; c < numCols; c++) {
        if (pp2Str[c] !== ' ') {
          const isZeroPlace = c === numCols - 1;
          const fill = isZeroPlace ? '#38bdf8' : (activeStepIdx === 1 ? '#fbbf24' : '#e2e8f0');
          left.push(svgTextEnd(colX[c], 160, pp2Str[c], { size: 18, weight: 800, fill }));
        }
      }
      left.push(`<line x1="${opX - 10}" y1="170" x2="${colX[numCols - 1] + 6}" y2="170" stroke="#94a3b8" stroke-width="2"/>`);
    }

    // Row 3: Total
    if (activeStepIdx >= 2) {
      const prodPadded = prodStr.padStart(numCols, ' ');
      const tFill = isFinal ? '#34d399' : '#fbbf24';
      for (let c = 0; c < numCols; c++) {
        if (prodPadded[c] !== ' ') left.push(svgTextEnd(colX[c], 196, prodPadded[c], { size: 19, weight: 800, fill: tFill }));
      }
    }

    let rightTitle = '';
    let rightLines = [];
    if (isFinal) {
      rightTitle = isBM ? 'Jawapan Akhir' : 'Final Answer';
      rightLines = [`${formatNumSpaced(prodTotal)} ✓`, `${formatNumSpaced(aVal)} × ${bVal}`];
    } else if (activeStepIdx === 0) {
      rightTitle = isBM ? `Darab Sa (× ${ones})` : `Multiply Ones (× ${ones})`;
      rightLines = [`${formatNumSpaced(aVal)} × ${ones}`, `= ${formatNumSpaced(pp1)}`];
    } else if (activeStepIdx === 1) {
      rightTitle = isBM ? `Darab Puluh (× ${tens}0)` : `Multiply Tens (× ${tens}0)`;
      rightLines = [isBM ? 'Tulis 0 di lajur Sa' : 'Put 0 in Ones', `${formatNumSpaced(aVal)} × ${tens * 10}`, `= ${formatNumSpaced(pp2)}`];
    } else {
      rightTitle = isBM ? 'Jumlahkan Baris' : 'Add Partial Products';
      rightLines = [`${formatNumSpaced(pp1)}`, `+ ${formatNumSpaced(pp2)}`, `= ${formatNumSpaced(prodTotal)}`];
    }

    return buildFrameSvg({
      height,
      stepIdx: activeStepIdx,
      totalSteps,
      lang,
      leftItems: left,
      rightTitle,
      rightLines,
      isFinal
    });
  };

  return {
    title: { bm: 'Kaedah 1: Bentuk Lazim', en: 'Method 1: Vertical Form' },
    steps: [
      {
        bm: `Langkah 1: Darab ${formatNumSpaced(aVal)} dengan digit Sa (${ones}): ${formatNumSpaced(aVal)} × ${ones} = ${formatNumSpaced(pp1)}.`,
        en: `Step 1: Multiply ${formatNumSpaced(aVal)} by the Ones digit (${ones}): ${formatNumSpaced(aVal)} × ${ones} = ${formatNumSpaced(pp1)}.`,
        svg: { bm: renderMul2Svg(0, 'bm'), en: renderMul2Svg(0, 'en') }
      },
      {
        bm: `Langkah 2: Letak 0 di lajur Sa, kemudian darab dengan digit Puluh (${tens}0): ${formatNumSpaced(aVal)} × ${tens * 10} = ${formatNumSpaced(pp2)}.`,
        en: `Step 2: Put 0 in the Ones place, then multiply by the Tens digit (${tens}0): ${formatNumSpaced(aVal)} × ${tens * 10} = ${formatNumSpaced(pp2)}.`,
        svg: { bm: renderMul2Svg(1, 'bm'), en: renderMul2Svg(1, 'en') }
      },
      {
        bm: `Langkah 3: Tambah kedua-dua hasil darab separa mengikut lajur: ${formatNumSpaced(pp1)} + ${formatNumSpaced(pp2)} = ${formatNumSpaced(prodTotal)}.`,
        en: `Step 3: Add both partial products by column: ${formatNumSpaced(pp1)} + ${formatNumSpaced(pp2)} = ${formatNumSpaced(prodTotal)}.`,
        svg: { bm: renderMul2Svg(2, 'bm'), en: renderMul2Svg(2, 'en') }
      },
      {
        bm: `Langkah 4: Hasil darab akhir bagi ${formatNumSpaced(aVal)} × ${bVal} ialah ${formatNumSpaced(prodTotal)}.`,
        en: `Step 4: The final product of ${formatNumSpaced(aVal)} × ${bVal} is ${formatNumSpaced(prodTotal)}.`,
        svg: { bm: renderMul2Svg(3, 'bm'), en: renderMul2Svg(3, 'en') }
      }
    ]
  };
}

function buildBentukLazimMethod(spec) {
  if (!spec || !spec.op) throw new Error('Missing op in spec');
  const op = String(spec.op).toLowerCase();
  if (op === 'div') return buildDivMethod(spec.a, spec.b);
  if (op === 'add') return buildAddMethod(spec.operands || [spec.a, spec.b]);
  if (op === 'sub') return buildSubMethod(spec.a, spec.b);
  if (op === 'mul') return buildMulMethod(spec.a, spec.b);
  throw new Error(`Unsupported operation: ${op}`);
}

module.exports = {
  buildBentukLazimMethod,
  buildDivMethod,
  buildAddMethod,
  buildSubMethod,
  buildMulMethod,
  formatNumSpaced
};
