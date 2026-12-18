$ErrorActionPreference = 'Stop'

function Dark-Svg {
    param(
        [string]$Badge,
        [string]$Diagram,
        [string]$BoxText,
        [string]$SubText,
        [bool]$IsFinal = $false,
        [string]$SubText2 = ''
    )
    $boxFill = if ($IsFinal) { '#065f46' } else { '#1e3a8a' }
    $boxStroke = if ($IsFinal) { '#34d399' } else { '#60a5fa' }
    $extra = ''
    if ($SubText2) {
        $extra = "<text x=`"308`" y=`"132`" text-anchor=`"middle`" font-family=`"Inter, sans-serif`" font-size=`"10`" font-weight=`"600`" fill=`"#94a3b8`">$SubText2</text>"
    }
    return "<svg viewBox=`"0 0 440 162`" xmlns=`"http://www.w3.org/2000/svg`" style=`"width:100%;max-width:440px;height:auto;`"><rect x=`"6`" y=`"6`" width=`"428`" height=`"150`" rx=`"10`" fill=`"#0f172a`"/><rect x=`"16`" y=`"14`" width=`"166`" height=`"20`" rx=`"5`" fill=`"#1e293b`" stroke=`"#475569`" stroke-width=`"1`"/><text x=`"99`" y=`"28`" text-anchor=`"middle`" font-family=`"JetBrains Mono, monospace`" font-size=`"9.5`" font-weight=`"700`" fill=`"#c7d2fe`">$Badge</text><g>$Diagram</g><rect x=`"196`" y=`"44`" width=`"224`" height=`"44`" rx=`"8`" fill=`"$boxFill`" stroke=`"$boxStroke`" stroke-width=`"1.8`"/><text x=`"308`" y=`"71`" text-anchor=`"middle`" font-family=`"JetBrains Mono, monospace`" font-size=`"13`" font-weight=`"800`" fill=`"#ffffff`">$BoxText</text><text x=`"308`" y=`"114`" text-anchor=`"middle`" font-family=`"Inter, sans-serif`" font-size=`"11`" font-weight=`"600`" fill=`"#cbd5e1`">$SubText</text>$extra</svg>"
}

function Make-Step {
    param(
        [int]$M, [int]$S,
        [string]$BmText, [string]$EnText,
        [string]$DiagBm, [string]$DiagEn,
        [string]$BoxBm, [string]$BoxEn,
        [string]$SubBm, [string]$SubEn
    )
    $isFinal = ($S -eq 4)
    return [ordered]@{
        bm = "Langkah $S`: $BmText"
        en = "Step $S`: $EnText"
        svg = [ordered]@{
            bm = (Dark-Svg -Badge "KAEDAH $M • LANGKAH $S/4" -Diagram $DiagBm -BoxText $BoxBm -SubText $SubBm -IsFinal $isFinal)
            en = (Dark-Svg -Badge "METHOD $M • STEP $S/4" -Diagram $DiagEn -BoxText $BoxEn -SubText $SubEn -IsFinal $isFinal)
        }
    }
}

function Make-Q {
    param(
        [string]$Id, [string]$SubId, [string]$SubBm, [string]$SubEn, [string]$Diff,
        [string]$ScrBm, [string]$ScrEn, [string]$PrBm, [string]$PrEn,
        [string[]]$OptsBm, [string[]]$OptsEn, [int]$AnsIdx,
        [string]$ExpBm, [string]$ExpEn,
        [string]$M1Bm, [string]$M1En, $M1Steps,
        [string]$M2Bm, [string]$M2En, $M2Steps
    )
    $opts = @()
    for ($i = 0; $i -lt 4; $i++) {
        $opts += [ordered]@{ bm = $OptsBm[$i]; en = $OptsEn[$i] }
    }
    return [ordered]@{
        id = $Id
        subtopic_id = $SubId
        subtopic_label = [ordered]@{ bm = $SubBm; en = $SubEn }
        difficulty = $Diff
        scratchEquation = [ordered]@{ bm = $ScrBm; en = $ScrEn }
        prompt = [ordered]@{ bm = $PrBm; en = $PrEn }
        options = $opts
        answerIndex = $AnsIdx
        explain = [ordered]@{ bm = $ExpBm; en = $ExpEn }
        methods = [ordered]@{
            m1 = [ordered]@{ title = [ordered]@{ bm = $M1Bm; en = $M1En }; steps = $M1Steps }
            m2 = [ordered]@{ title = [ordered]@{ bm = $M2Bm; en = $M2En }; steps = $M2Steps }
        }
    }
}

function Svg-Rect([string]$Top, [string]$Right) {
    return "<rect x=`"46`" y=`"58`" width=`"112`" height=`"68`" fill=`"#1d4ed8`" fill-opacity=`"0.24`" stroke=`"#38bdf8`" stroke-width=`"2.2`"/><text x=`"102`" y=`"52`" text-anchor=`"middle`" font-family=`"JetBrains Mono, monospace`" font-size=`"9.5`" font-weight=`"700`" fill=`"#93c5fd`">$Top</text><text x=`"164`" y=`"95`" font-family=`"JetBrains Mono, monospace`" font-size=`"9.5`" font-weight=`"700`" fill=`"#fde68a`">$Right</text>"
}

function Svg-Square([string]$Side) {
    return "<rect x=`"64`" y=`"54`" width=`"76`" height=`"76`" fill=`"#1d4ed8`" fill-opacity=`"0.24`" stroke=`"#38bdf8`" stroke-width=`"2.2`"/><line x1=`"99`" y1=`"50`" x2=`"105`" y2=`"58`" stroke=`"#fde68a`" stroke-width=`"1.8`"/><line x1=`"99`" y1=`"126`" x2=`"105`" y2=`"134`" stroke=`"#fde68a`" stroke-width=`"1.8`"/><line x1=`"60`" y1=`"89`" x2=`"68`" y2=`"95`" stroke=`"#fde68a`" stroke-width=`"1.8`"/><line x1=`"136`" y1=`"89`" x2=`"144`" y2=`"95`" stroke=`"#fde68a`" stroke-width=`"1.8`"/><text x=`"102`" y=`"47`" text-anchor=`"middle`" font-family=`"JetBrains Mono, monospace`" font-size=`"9.5`" font-weight=`"700`" fill=`"#fde68a`">$Side</text>"
}

function Svg-Tri([string]$Left, [string]$Right, [string]$Bot, [bool]$Iso = $false) {
    $ticks = if ($Iso) { "<line x1=`"68`" y1=`"84`" x2=`"78`" y2=`"90`" stroke=`"#fde68a`" stroke-width=`"1.8`"/><line x1=`"136`" y1=`"84`" x2=`"126`" y2=`"90`" stroke=`"#fde68a`" stroke-width=`"1.8`"/>" } else { '' }
    return "<polygon points=`"102,48 48,126 156,126`" fill=`"#1d4ed8`" fill-opacity=`"0.24`" stroke=`"#38bdf8`" stroke-width=`"2.2`"/>$ticks<text x=`"64`" y=`"84`" text-anchor=`"end`" font-family=`"JetBrains Mono, monospace`" font-size=`"9.5`" font-weight=`"700`" fill=`"#93c5fd`">$Left</text><text x=`"140`" y=`"84`" font-family=`"JetBrains Mono, monospace`" font-size=`"9.5`" font-weight=`"700`" fill=`"#93c5fd`">$Right</text><text x=`"102`" y=`"141`" text-anchor=`"middle`" font-family=`"JetBrains Mono, monospace`" font-size=`"9.5`" font-weight=`"700`" fill=`"#fde68a`">$Bot</text>"
}

function Svg-RegPoly([string]$N, [string]$S) {
    return "<polygon points=`"102,48 142,74 128,122 76,122 62,74`" fill=`"#1d4ed8`" fill-opacity=`"0.24`" stroke=`"#38bdf8`" stroke-width=`"2.2`"/><line x1=`"119`" y1=`"57`" x2=`"125`" y2=`"65`" stroke=`"#fde68a`" stroke-width=`"1.8`"/><line x1=`"132`" y1=`"96`" x2=`"139`" y2=`"100`" stroke=`"#fde68a`" stroke-width=`"1.8`"/><line x1=`"100`" y1=`"118`" x2=`"104`" y2=`"126`" stroke=`"#fde68a`" stroke-width=`"1.8`"/><line x1=`"65`" y1=`"96`" x2=`"72`" y2=`"100`" stroke=`"#fde68a`" stroke-width=`"1.8`"/><line x1=`"79`" y1=`"57`" x2=`"85`" y2=`"65`" stroke=`"#fde68a`" stroke-width=`"1.8`"/><text x=`"102`" y=`"92`" text-anchor=`"middle`" font-family=`"JetBrains Mono, monospace`" font-size=`"9.5`" font-weight=`"700`" fill=`"#ffffff`">$N</text><text x=`"102`" y=`"141`" text-anchor=`"middle`" font-family=`"JetBrains Mono, monospace`" font-size=`"9.5`" font-weight=`"700`" fill=`"#fde68a`">$S</text>"
}

function Svg-LShape([string]$W, [string]$H, [string]$A, [string]$B, [string]$MissH = '?', [string]$MissV = '?') {
    return "<polygon points=`"48,54 96,54 96,88 156,88 156,128 48,128`" fill=`"#1d4ed8`" fill-opacity=`"0.24`" stroke=`"#38bdf8`" stroke-width=`"2.2`"/><text x=`"72`" y=`"49`" text-anchor=`"middle`" font-family=`"JetBrains Mono, monospace`" font-size=`"9`" font-weight=`"700`" fill=`"#93c5fd`">$A</text><text x=`"103`" y=`"75`" font-family=`"JetBrains Mono, monospace`" font-size=`"9`" font-weight=`"700`" fill=`"#fde68a`">$MissV</text><text x=`"128`" y=`"83`" text-anchor=`"middle`" font-family=`"JetBrains Mono, monospace`" font-size=`"9`" font-weight=`"700`" fill=`"#fde68a`">$MissH</text><text x=`"163`" y=`"112`" font-family=`"JetBrains Mono, monospace`" font-size=`"9`" font-weight=`"700`" fill=`"#93c5fd`">$B</text><text x=`"102`" y=`"142`" text-anchor=`"middle`" font-family=`"JetBrains Mono, monospace`" font-size=`"9`" font-weight=`"700`" fill=`"#93c5fd`">$W</text><text x=`"41`" y=`"95`" text-anchor=`"end`" font-family=`"JetBrains Mono, monospace`" font-size=`"9`" font-weight=`"700`" fill=`"#93c5fd`">$H</text>"
}

$notes = [ordered]@{
    title = [ordered]@{ bm = "📖 Nota Konsep: Perimeter"; en = "📖 Concept Notes: Perimeter" }
    sections = @(
        [ordered]@{
            heading = [ordered]@{ bm = "1. Asas Perimeter & Penukaran Unit Panjang"; en = "1. Perimeter Basics & Length Unit Conversion" }
            body = [ordered]@{
                bm = "Perimeter ialah jumlah panjang kesemua sisi di SEMPADAN LUAR suatu bentuk tertutup sahaja. Garis pembahagi di bahagian dalam bentuk TIDAK dikira dalam perimeter. Sebelum menambah, pastikan semua ukuran ditukar kepada unit yang sama: 1 cm = 10 mm, 1 m = 100 cm, dan 1 km = 1000 m."
                en = "Perimeter is the total length around the OUTSIDE boundary of a closed shape only. Interior dividing lines are NOT counted in the perimeter. Before adding, convert all measurements into the same unit: 1 cm = 10 mm, 1 m = 100 cm, and 1 km = 1000 m."
            }
            example = [ordered]@{
                bm = "Sebuah segi empat tepat berpanjang 1.2 m dan lebar 80 cm: tukar 1.2 m = 120 cm. Maka P = 120 + 80 + 120 + 80 = 400 cm (atau 4 m)."
                en = "A rectangle is 1.2 m long and 80 cm wide: convert 1.2 m = 120 cm. Then P = 120 + 80 + 120 + 80 = 400 cm (or 4 m)."
            }
            tip = [ordered]@{
                bm = "Bayangkan anda berjalan mengelilingi pagar luar taman sekali pusingan — hanya pagar luar yang dilalui, bukan laluan di tengah taman!"
                en = "Imagine walking once around the outer fence of a park — only the outside fence is walked, never the path cutting across the middle!"
            }
            highlight = [ordered]@{
                bm = "PERANGKAP LAZIM: (1) Mengira garis putus-putus/pembahagi di dalam rajah. (2) Menambah terus nombor berbeza unit (misalnya 2 m + 50 cm ≠ 52 cm)!"
                en = "COMMON TRAPS: (1) Counting interior dividing lines inside a figure. (2) Adding numbers with mismatched units directly (e.g., 2 m + 50 cm ≠ 52 cm)!"
            }
            svg = [ordered]@{
                bm = '<svg viewBox="0 0 440 156" xmlns="http://www.w3.org/2000/svg" style="width:100%;max-width:440px;height:auto;"><rect x="6" y="6" width="428" height="144" rx="10" fill="#f8fafc" stroke="#cbd5e1" stroke-width="1.5"/><rect x="16" y="16" width="202" height="124" rx="8" fill="#ecfdf5" stroke="#10b981" stroke-width="1.5"/><text x="117" y="34" text-anchor="middle" font-size="10" font-weight="800" fill="#065f46">✓ SEMPADAN LUAR SAHAJA</text><rect x="48" y="52" width="138" height="58" fill="#d1fae5" stroke="#059669" stroke-width="2.6"/><line x1="117" y1="52" x2="117" y2="110" stroke="#dc2626" stroke-width="2" stroke-dasharray="4,3"/><text x="117" y="47" text-anchor="middle" font-size="9" font-weight="700" fill="#047857">120 cm</text><text x="192" y="84" font-size="9" font-weight="700" fill="#047857">80 cm</text><text x="117" y="84" text-anchor="middle" font-size="8.5" font-weight="800" fill="#b91c1c">Dalam ✗</text><text x="117" y="128" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#065f46">P = 2(120+80) = 400 cm</text><rect x="228" y="16" width="196" height="124" rx="8" fill="#eff6ff" stroke="#3b82f6" stroke-width="1.5"/><text x="326" y="34" text-anchor="middle" font-size="10" font-weight="800" fill="#1e40af">PENUKARAN UNIT</text><text x="326" y="62" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="10" font-weight="700" fill="#1d4ed8">1 cm = 10 mm</text><text x="326" y="84" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="10" font-weight="700" fill="#1d4ed8">1 m = 100 cm</text><text x="326" y="106" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="10" font-weight="700" fill="#1d4ed8">1 km = 1000 m</text><text x="326" y="128" text-anchor="middle" font-size="8.5" font-weight="700" fill="#475569">Samakan unit sebelum kira</text></svg>'
                en = '<svg viewBox="0 0 440 156" xmlns="http://www.w3.org/2000/svg" style="width:100%;max-width:440px;height:auto;"><rect x="6" y="6" width="428" height="144" rx="10" fill="#f8fafc" stroke="#cbd5e1" stroke-width="1.5"/><rect x="16" y="16" width="202" height="124" rx="8" fill="#ecfdf5" stroke="#10b981" stroke-width="1.5"/><text x="117" y="34" text-anchor="middle" font-size="10" font-weight="800" fill="#065f46">✓ OUTER BOUNDARY ONLY</text><rect x="48" y="52" width="138" height="58" fill="#d1fae5" stroke="#059669" stroke-width="2.6"/><line x1="117" y1="52" x2="117" y2="110" stroke="#dc2626" stroke-width="2" stroke-dasharray="4,3"/><text x="117" y="47" text-anchor="middle" font-size="9" font-weight="700" fill="#047857">120 cm</text><text x="192" y="84" font-size="9" font-weight="700" fill="#047857">80 cm</text><text x="117" y="84" text-anchor="middle" font-size="8.5" font-weight="800" fill="#b91c1c">Inside ✗</text><text x="117" y="128" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#065f46">P = 2(120+80) = 400 cm</text><rect x="228" y="16" width="196" height="124" rx="8" fill="#eff6ff" stroke="#3b82f6" stroke-width="1.5"/><text x="326" y="34" text-anchor="middle" font-size="10" font-weight="800" fill="#1e40af">UNIT CONVERSION</text><text x="326" y="62" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="10" font-weight="700" fill="#1d4ed8">1 cm = 10 mm</text><text x="326" y="84" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="10" font-weight="700" fill="#1d4ed8">1 m = 100 cm</text><text x="326" y="106" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="10" font-weight="700" fill="#1d4ed8">1 km = 1000 m</text><text x="326" y="128" text-anchor="middle" font-size="8.5" font-weight="700" fill="#475569">Match units before adding</text></svg>'
            }
        },
        [ordered]@{
            heading = [ordered]@{ bm = "2. Perimeter Bentuk Asas & Poligon Sekata"; en = "2. Perimeter of Basic Shapes & Regular Polygons" }
            body = [ordered]@{
                bm = "Gunakan sifat sisi sama dan tanda senggatan ('/') untuk mengelak daripada tertinggal sisi: Segi empat sama & Rombus = 4s; Segi empat tepat & Segi empat selari = 2(p + l); Lelayang = 2(a + b); Segi tiga & Trapezium = jumlah semua sisi; Poligon sekata (n sisi sama panjang s) = n × s."
                en = "Use equal-side properties and tick marks ('/') so no side is missed: Square & Rhombus = 4s; Rectangle & Parallelogram = 2(p + l); Kite = 2(a + b); Triangle & Trapezium = sum of all sides; Regular polygon (n equal sides of length s) = n × s."
            }
            example = [ordered]@{
                bm = "Segi empat tepat 11 cm × 5 cm → P = 2(11 + 5) = 32 cm. Rombus bersisi 7 cm → P = 4 × 7 = 28 cm. Pentagon sekata (n = 5) bersisi 6 cm → P = 5 × 6 = 30 cm."
                en = "Rectangle 11 cm × 5 cm → P = 2(11 + 5) = 32 cm. Rhombus of side 7 cm → P = 4 × 7 = 28 cm. Regular pentagon (n = 5) of side 6 cm → P = 5 × 6 = 30 cm."
            }
            tip = [ordered]@{
                bm = "Jika soalan melukis tanda senggatan yang sama ('/' atau '//') pada dua atau lebih sisi, sisi-sisi itu mempunyai panjang yang sama walaupun nombornya hanya ditulis sekali!"
                en = "If a diagram shows matching tick marks ('/' or '//') on two or more sides, those sides share the same length even if the number is labelled only once!"
            }
            highlight = [ordered]@{
                bm = "INGAT: Segi empat tepat mempunyai 4 sisi (bukan 2 sisi!). Rumus 2(p + l) bermakna panjang dan lebar masing-masing digandakan dua."
                en = "REMEMBER: A rectangle has 4 sides (not 2 sides!). The formula 2(p + l) doubles both the length and the width."
            }
            svg = [ordered]@{
                bm = '<svg viewBox="0 0 440 160" xmlns="http://www.w3.org/2000/svg" style="width:100%;max-width:440px;height:auto;"><rect x="6" y="6" width="428" height="148" rx="10" fill="#f8fafc" stroke="#cbd5e1" stroke-width="1.5"/><rect x="24" y="34" width="104" height="58" fill="#dbeafe" stroke="#2563eb" stroke-width="2"/><text x="76" y="28" text-anchor="middle" font-size="9.5" font-weight="800" fill="#1d4ed8">11 cm</text><text x="133" y="66" font-size="9.5" font-weight="800" fill="#1d4ed8">5 cm</text><text x="76" y="114" text-anchor="middle" font-size="9.5" font-weight="800" fill="#1e3a8a">S.E. Tepat</text><text x="76" y="132" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#1d4ed8">2(11+5)=32 cm</text><polygon points="224,26 264,63 224,100 184,63" fill="#d1fae5" stroke="#059669" stroke-width="2"/><line x1="241" y1="40" x2="247" y2="48" stroke="#047857" stroke-width="1.8"/><line x1="201" y1="40" x2="207" y2="48" stroke="#047857" stroke-width="1.8"/><line x1="241" y1="78" x2="247" y2="86" stroke="#047857" stroke-width="1.8"/><line x1="201" y1="78" x2="207" y2="86" stroke="#047857" stroke-width="1.8"/><text x="258" y="42" font-size="9.5" font-weight="800" fill="#047857">7 cm</text><text x="224" y="114" text-anchor="middle" font-size="9.5" font-weight="800" fill="#065f46">Rombus</text><text x="224" y="132" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#047857">4×7 = 28 cm</text><polygon points="362,28 400,54 385,96 339,96 324,54" fill="#fef3c7" stroke="#d97706" stroke-width="2"/><text x="362" y="68" text-anchor="middle" font-size="9.5" font-weight="800" fill="#92400e">n = 5</text><text x="362" y="114" text-anchor="middle" font-size="9.5" font-weight="800" fill="#92400e">Pentagon (s=6)</text><text x="362" y="132" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#b45309">5×6 = 30 cm</text></svg>'
                en = '<svg viewBox="0 0 440 160" xmlns="http://www.w3.org/2000/svg" style="width:100%;max-width:440px;height:auto;"><rect x="6" y="6" width="428" height="148" rx="10" fill="#f8fafc" stroke="#cbd5e1" stroke-width="1.5"/><rect x="24" y="34" width="104" height="58" fill="#dbeafe" stroke="#2563eb" stroke-width="2"/><text x="76" y="28" text-anchor="middle" font-size="9.5" font-weight="800" fill="#1d4ed8">11 cm</text><text x="133" y="66" font-size="9.5" font-weight="800" fill="#1d4ed8">5 cm</text><text x="76" y="114" text-anchor="middle" font-size="9.5" font-weight="800" fill="#1e3a8a">Rectangle</text><text x="76" y="132" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#1d4ed8">2(11+5)=32 cm</text><polygon points="224,26 264,63 224,100 184,63" fill="#d1fae5" stroke="#059669" stroke-width="2"/><line x1="241" y1="40" x2="247" y2="48" stroke="#047857" stroke-width="1.8"/><line x1="201" y1="40" x2="207" y2="48" stroke="#047857" stroke-width="1.8"/><line x1="241" y1="78" x2="247" y2="86" stroke="#047857" stroke-width="1.8"/><line x1="201" y1="78" x2="207" y2="86" stroke="#047857" stroke-width="1.8"/><text x="258" y="42" font-size="9.5" font-weight="800" fill="#047857">7 cm</text><text x="224" y="114" text-anchor="middle" font-size="9.5" font-weight="800" fill="#065f46">Rhombus</text><text x="224" y="132" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#047857">4×7 = 28 cm</text><polygon points="362,28 400,54 385,96 339,96 324,54" fill="#fef3c7" stroke="#d97706" stroke-width="2"/><text x="362" y="68" text-anchor="middle" font-size="9.5" font-weight="800" fill="#92400e">n = 5</text><text x="362" y="114" text-anchor="middle" font-size="9.5" font-weight="800" fill="#92400e">Pentagon (s=6)</text><text x="362" y="132" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#b45309">5×6 = 30 cm</text></svg>'
            }
        },
        [ordered]@{
            heading = [ordered]@{ bm = "3. Perimeter Bentuk Gabungan (L-Shape, T-Shape & Bercantum)"; en = "3. Composite Shapes Perimeter (L-Shape, T-Shape & Joined)" }
            body = [ordered]@{
                bm = "Untuk bentuk gabungan: (1) Cari semua sisi luar yang tidak berlabel menggunakan sisi bertentangan yang selari (jumlah panjang atas = jumlah panjang bawah; jumlah tinggi kiri = jumlah tinggi kanan). (2) Apabila dua bentuk dicantumkan, sempadan cantuman di bahagian DALAM hilang daripada sempadan luar dan TIDAK boleh ditambah!"
                en = "For composite shapes: (1) Find any unlabelled outer sides using parallel opposite edges (total top = total bottom; total left = total right). (2) When two shapes are joined together, the shared interior joining edge disappears from the outside boundary and must NOT be added!"
            }
            example = [ordered]@{
                bm = "Bentuk-L berlebar 10 cm, tinggi 8 cm, lebar atas 4 cm, tinggi kanan 3 cm: sisi hilang mendatar = 10 − 4 = 6 cm; sisi hilang menegak = 8 − 3 = 5 cm. Jumlah P = 10 + 8 + 4 + 5 + 6 + 3 = 36 cm (sama dengan 2 × (10 + 8)!)."
                en = "L-shape with base 10 cm, left 8 cm, top 4 cm, right 3 cm: missing horizontal = 10 − 4 = 6 cm; missing vertical = 8 − 3 = 5 cm. Total P = 10 + 8 + 4 + 5 + 6 + 3 = 36 cm (equals 2 × (10 + 8)!)."
            }
            tip = [ordered]@{
                bm = "Semakan 'Tolak Keluar' bagi bentuk-L: bayangkan sudut lekuk ditolak keluar membentuk segi empat tepat penuh — perimeternya sentiasa sama dengan 2(lebar penuh + tinggi penuh)!"
                en = "'Push-Out' check for L-shapes: imagine pushing the inward corner out to form a full rectangle — the perimeter always equals 2(full width + full height)!"
            }
            highlight = [ordered]@{
                bm = "AWAS: Jangan tambah dua perimeter berasingan terus apabila bentuk dicantum! Sentiasa tolak 2 kali panjang sisi cantuman dalaman, atau jejak sempadan luar satu demi satu."
                en = "WATCH OUT: Never just add two separate perimeters when shapes are joined! Always subtract twice the shared internal edge, or trace the outer boundary one side at a time."
            }
            svg = [ordered]@{
                bm = '<svg viewBox="0 0 440 160" xmlns="http://www.w3.org/2000/svg" style="width:100%;max-width:440px;height:auto;"><rect x="6" y="6" width="428" height="148" rx="10" fill="#f8fafc" stroke="#cbd5e1" stroke-width="1.5"/><polygon points="42,32 90,32 90,74 162,74 162,118 42,118" fill="#dbeafe" stroke="#2563eb" stroke-width="2.2"/><text x="66" y="26" text-anchor="middle" font-size="9" font-weight="800" fill="#1d4ed8">4 cm</text><text x="96" y="56" font-size="9" font-weight="800" fill="#dc2626">5 cm</text><text x="126" y="68" text-anchor="middle" font-size="9" font-weight="800" fill="#dc2626">6 cm</text><text x="168" y="99" font-size="9" font-weight="800" fill="#1d4ed8">3 cm</text><text x="102" y="132" text-anchor="middle" font-size="9" font-weight="800" fill="#1d4ed8">10 cm</text><text x="36" y="78" text-anchor="end" font-size="9" font-weight="800" fill="#1d4ed8">8 cm</text><text x="102" y="146" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="800" fill="#1e3a8a">P = 36 cm</text><rect x="228" y="18" width="194" height="124" rx="8" fill="#fef2f2" stroke="#ef4444" stroke-width="1.3"/><polygon points="262,48 334,48 378,82 334,116 262,116" fill="#fee2e2" stroke="#dc2626" stroke-width="2"/><line x1="334" y1="48" x2="334" y2="116" stroke="#991b1b" stroke-width="2" stroke-dasharray="4,3"/><text x="325" y="85" text-anchor="end" font-size="8.5" font-weight="800" fill="#991b1b">Dalam ✗</text><text x="325" y="134" text-anchor="middle" font-size="9" font-weight="800" fill="#991b1b">Sisi cantuman tidak dikira!</text></svg>'
                en = '<svg viewBox="0 0 440 160" xmlns="http://www.w3.org/2000/svg" style="width:100%;max-width:440px;height:auto;"><rect x="6" y="6" width="428" height="148" rx="10" fill="#f8fafc" stroke="#cbd5e1" stroke-width="1.5"/><polygon points="42,32 90,32 90,74 162,74 162,118 42,118" fill="#dbeafe" stroke="#2563eb" stroke-width="2.2"/><text x="66" y="26" text-anchor="middle" font-size="9" font-weight="800" fill="#1d4ed8">4 cm</text><text x="96" y="56" font-size="9" font-weight="800" fill="#dc2626">5 cm</text><text x="126" y="68" text-anchor="middle" font-size="9" font-weight="800" fill="#dc2626">6 cm</text><text x="168" y="99" font-size="9" font-weight="800" fill="#1d4ed8">3 cm</text><text x="102" y="132" text-anchor="middle" font-size="9" font-weight="800" fill="#1d4ed8">10 cm</text><text x="36" y="78" text-anchor="end" font-size="9" font-weight="800" fill="#1d4ed8">8 cm</text><text x="102" y="146" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="800" fill="#1e3a8a">P = 36 cm</text><rect x="228" y="18" width="194" height="124" rx="8" fill="#fef2f2" stroke="#ef4444" stroke-width="1.3"/><polygon points="262,48 334,48 378,82 334,116 262,116" fill="#fee2e2" stroke="#dc2626" stroke-width="2"/><line x1="334" y1="48" x2="334" y2="116" stroke="#991b1b" stroke-width="2" stroke-dasharray="4,3"/><text x="325" y="85" text-anchor="end" font-size="8.5" font-weight="800" fill="#991b1b">Inside ✗</text><text x="325" y="134" text-anchor="middle" font-size="9" font-weight="800" fill="#991b1b">Joined edge is NOT counted!</text></svg>'
            }
        },
        [ordered]@{
            heading = [ordered]@{ bm = "4. Mencari Sisi Hilang & Algebra Perimeter"; en = "4. Finding Missing Sides & Perimeter Algebra" }
            body = [ordered]@{
                bm = "Apabila perimeter P diberi dan satu sisi hilang: bagi segi empat tepat, guna P ÷ 2 = p + l atau tolak dua sisi yang diketahui daripada P lalu bahagi 2. Bagi soalan algebra, bentukkan persamaan linear daripada jumlah kesemua sisi luar = P, kumpulkan sebutan serupa, kemudian selesaikan untuk x."
                en = "When perimeter P is given and a side is missing: for a rectangle, use P ÷ 2 = p + l or subtract the two known sides from P and divide by 2. For algebra problems, form a linear equation by summing all outer sides = P, collect like terms, then solve for x."
            }
            example = [ordered]@{
                bm = "Segi empat tepat mempunyai panjang (x + 3) cm, lebar x cm, dan perimeter 38 cm: 2(x + 3) + 2x = 38 → 4x + 6 = 38 → 4x = 32 → x = 8 cm."
                en = "A rectangle has length (x + 3) cm, width x cm, and perimeter 38 cm: 2(x + 3) + 2x = 38 → 4x + 6 = 38 → 4x = 32 → x = 8 cm."
            }
            tip = [ordered]@{
                bm = "Cara pantas mencari sisi hilang segi empat tepat: bahagi perimeter dengan 2 dahulu untuk dapat (panjang + lebar), barulah tolak sisi yang diberi!"
                en = "Fast way to find a rectangle's missing side: divide the perimeter by 2 first to get (length + width), then subtract the given side!"
            }
            highlight = [ordered]@{
                bm = "PERINGATAN: Sentiasa semak sama ada soalan meminta nilai pemboleh ubah 'x' ATAU panjang sebenar sisi seperti '(x + 3)'!"
                en = "REMINDER: Always check whether the question asks for the variable 'x' OR the actual side length such as '(x + 3)'!"
            }
            svg = [ordered]@{
                bm = '<svg viewBox="0 0 440 150" xmlns="http://www.w3.org/2000/svg" style="width:100%;max-width:440px;height:auto;"><rect x="6" y="6" width="428" height="138" rx="10" fill="#f8fafc" stroke="#cbd5e1" stroke-width="1.5"/><rect x="32" y="38" width="136" height="72" fill="#ede9fe" stroke="#7c3aed" stroke-width="2.2"/><text x="100" y="30" text-anchor="middle" font-size="10" font-weight="800" fill="#5b21b6">x + 3</text><text x="176" y="78" font-size="10" font-weight="800" fill="#5b21b6">x</text><text x="100" y="78" text-anchor="middle" font-size="10" font-weight="800" fill="#4c1d95">P = 38 cm</text><rect x="212" y="22" width="208" height="106" rx="8" fill="#f5f3ff" stroke="#8b5cf6" stroke-width="1.5"/><text x="316" y="44" text-anchor="middle" font-size="10" font-weight="800" fill="#5b21b6">PERSAMAAN LINEAR</text><text x="316" y="68" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="10.5" font-weight="700" fill="#4c1d95">2(x + 3) + 2x = 38</text><text x="316" y="90" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="10.5" font-weight="700" fill="#4c1d95">4x + 6 = 38 → 4x = 32</text><text x="316" y="114" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="11" font-weight="800" fill="#047857">x = 8 cm</text></svg>'
                en = '<svg viewBox="0 0 440 150" xmlns="http://www.w3.org/2000/svg" style="width:100%;max-width:440px;height:auto;"><rect x="6" y="6" width="428" height="138" rx="10" fill="#f8fafc" stroke="#cbd5e1" stroke-width="1.5"/><rect x="32" y="38" width="136" height="72" fill="#ede9fe" stroke="#7c3aed" stroke-width="2.2"/><text x="100" y="30" text-anchor="middle" font-size="10" font-weight="800" fill="#5b21b6">x + 3</text><text x="176" y="78" font-size="10" font-weight="800" fill="#5b21b6">x</text><text x="100" y="78" text-anchor="middle" font-size="10" font-weight="800" fill="#4c1d95">P = 38 cm</text><rect x="212" y="22" width="208" height="106" rx="8" fill="#f5f3ff" stroke="#8b5cf6" stroke-width="1.5"/><text x="316" y="44" text-anchor="middle" font-size="10" font-weight="800" fill="#5b21b6">LINEAR EQUATION</text><text x="316" y="68" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="10.5" font-weight="700" fill="#4c1d95">2(x + 3) + 2x = 38</text><text x="316" y="90" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="10.5" font-weight="700" fill="#4c1d95">4x + 6 = 38 → 4x = 32</text><text x="316" y="114" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="11" font-weight="800" fill="#047857">x = 8 cm</text></svg>'
            }
        },
        [ordered]@{
            heading = [ordered]@{ bm = "5. Anggaran Perimeter Grid & Aplikasi Harian (KBAT)"; en = "5. Grid Perimeter Estimation & Daily Applications (HOTS)" }
            body = [ordered]@{
                bm = "Untuk bentuk melengkung tidak sekata pada grid 1 cm × 1 cm, perimeter dianggarkan menggunakan benang/tali yang dililit mengikut sempadan luar atau dengan membilang segmen unit di sepanjang lilitan (lengkok pepenjuru kecil ≈ 1.4 cm). Dalam masalah pagar: tolak lebar pintu pagar daripada perimeter; bagi pagar berlapis atau larian berbilang pusingan, darabkan perimeter dengan bilangan pusingan."
                en = "For irregular curved shapes on a 1 cm × 1 cm grid, estimate perimeter using a thread traced along the outer boundary or by counting grid boundary segments (diagonal corner arcs ≈ 1.4 cm). In fencing problems: subtract any gate opening from the perimeter; for multi-round wire or running tracks, multiply the perimeter by the number of rounds."
            }
            example = [ordered]@{
                bm = "Taman 12 m × 8 m berpagar dengan pintu pagar 2 m: perimeter penuh = 2(12 + 8) = 40 m; panjang pagar = 40 − 2 = 38 m. Jika dawai 3 lapis, jumlah dawai = 38 × 3 = 114 m."
                en = "A 12 m × 8 m garden fenced with a 2 m gate: full perimeter = 2(12 + 8) = 40 m; fence length = 40 − 2 = 38 m. For 3 layers of wire, total wire = 38 × 3 = 114 m."
            }
            tip = [ordered]@{
                bm = "Semasa mengira kos pagar, sentiasa ikut turutan 3 langkah: (1) Kira perimeter penuh → (2) Tolak pintu pagar (jika ada) & darab bilangan lapis → (3) Darab harga per meter!"
                en = "When calculating fencing cost, follow 3 steps: (1) Find full perimeter → (2) Subtract any gate & multiply by layers → (3) Multiply by cost per metre!"
            }
            highlight = [ordered]@{
                bm = "AWAS KBAT: Pintu pagar TIDAK dipasang pagar, jadi mesti DITOLAK! Sebaliknya, bilangan pusingan/lapisan dawai mesti DIDARAB."
                en = "HOTS ALERT: A gate opening is NOT fenced, so it must be SUBTRACTED! Conversely, multiple rounds/layers of wire must be MULTIPLIED."
            }
            svg = [ordered]@{
                bm = '<svg viewBox="0 0 440 156" xmlns="http://www.w3.org/2000/svg" style="width:100%;max-width:440px;height:auto;"><rect x="6" y="6" width="428" height="144" rx="10" fill="#f8fafc" stroke="#cbd5e1" stroke-width="1.5"/><rect x="16" y="16" width="190" height="124" rx="8" fill="#eff6ff" stroke="#3b82f6" stroke-width="1.4"/><text x="111" y="33" text-anchor="middle" font-size="9.5" font-weight="800" fill="#1e40af">GRID 1 cm × 1 cm</text><path d="M63 44 V116 M87 44 V116 M111 44 V116 M135 44 V116 M159 44 V116 M45 56 H177 M45 80 H177 M45 104 H177" stroke="#bfdbfe" stroke-width="1"/><ellipse cx="111" cy="80" rx="44" ry="22" fill="#93c5fd" fill-opacity="0.4" stroke="#1d4ed8" stroke-width="2.2"/><text x="111" y="131" text-anchor="middle" font-size="9" font-weight="700" fill="#1e40af">Anggaran ≈ 14 cm</text><rect x="218" y="16" width="206" height="124" rx="8" fill="#ecfdf5" stroke="#10b981" stroke-width="1.4"/><text x="321" y="33" text-anchor="middle" font-size="9.5" font-weight="800" fill="#065f46">PAGAR &amp; PINTU (2 m)</text><rect x="252" y="48" width="138" height="58" fill="#d1fae5" stroke="#059669" stroke-width="2.4"/><line x1="305" y1="106" x2="337" y2="106" stroke="#f8fafc" stroke-width="4"/><text x="321" y="44" text-anchor="middle" font-size="9" font-weight="700" fill="#047857">12 m</text><text x="396" y="80" font-size="9" font-weight="700" fill="#047857">8 m</text><text x="321" y="116" text-anchor="middle" font-size="8.5" font-weight="800" fill="#dc2626">Pintu 2 m</text><text x="321" y="133" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="800" fill="#065f46">40 − 2 = 38 m</text></svg>'
                en = '<svg viewBox="0 0 440 156" xmlns="http://www.w3.org/2000/svg" style="width:100%;max-width:440px;height:auto;"><rect x="6" y="6" width="428" height="144" rx="10" fill="#f8fafc" stroke="#cbd5e1" stroke-width="1.5"/><rect x="16" y="16" width="190" height="124" rx="8" fill="#eff6ff" stroke="#3b82f6" stroke-width="1.4"/><text x="111" y="33" text-anchor="middle" font-size="9.5" font-weight="800" fill="#1e40af">1 cm × 1 cm GRID</text><path d="M63 44 V116 M87 44 V116 M111 44 V116 M135 44 V116 M159 44 V116 M45 56 H177 M45 80 H177 M45 104 H177" stroke="#bfdbfe" stroke-width="1"/><ellipse cx="111" cy="80" rx="44" ry="22" fill="#93c5fd" fill-opacity="0.4" stroke="#1d4ed8" stroke-width="2.2"/><text x="111" y="131" text-anchor="middle" font-size="9" font-weight="700" fill="#1e40af">Estimate ≈ 14 cm</text><rect x="218" y="16" width="206" height="124" rx="8" fill="#ecfdf5" stroke="#10b981" stroke-width="1.4"/><text x="321" y="33" text-anchor="middle" font-size="9.5" font-weight="800" fill="#065f46">FENCE &amp; GATE (2 m)</text><rect x="252" y="48" width="138" height="58" fill="#d1fae5" stroke="#059669" stroke-width="2.4"/><line x1="305" y1="106" x2="337" y2="106" stroke="#f8fafc" stroke-width="4"/><text x="321" y="44" text-anchor="middle" font-size="9" font-weight="700" fill="#047857">12 m</text><text x="396" y="80" font-size="9" font-weight="700" fill="#047857">8 m</text><text x="321" y="116" text-anchor="middle" font-size="8.5" font-weight="800" fill="#dc2626">Gate 2 m</text><text x="321" y="133" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="800" fill="#065f46">40 − 2 = 38 m</text></svg>'
            }
        }
    )
}

Write-Output "Notes built successfully"
