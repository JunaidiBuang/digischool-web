$qs = New-Object System.Collections.ArrayList

# Ladder 1: asas-perimeter-unit (01..07)
$L1_id = 'asas-perimeter-unit'
$L1_bm = 'Tangga 1: Asas Perimeter & Penukaran Unit'
$L1_en = 'Step 1: Perimeter Basics & Unit Conversion'

# 01 (easy, 0)
$d_poly = '<polygon points="56,52 146,52 158,118 48,118" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="102" y1="52" x2="102" y2="118" stroke="#f87171" stroke-width="2" stroke-dasharray="4,3"/>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-01' $L1_id $L1_bm $L1_en 'easy' `
    'Maksud perimeter bentuk tertutup' 'Meaning of perimeter of closed shape' `
    'Apakah yang dimaksudkan dengan perimeter bagi suatu bentuk tertutup 2D?' `
    'What is meant by the perimeter of a closed 2D shape?' `
    @('Jumlah panjang semua sisi di sempadan luarnya','Luas kawasan di bahagian dalam bentuk','Panjang garis pembahagi di tengah bentuk','Hasil darab panjang dengan lebarnya') `
    @('Total length of all sides along its outer boundary','Area of the region inside the shape','Length of a dividing line inside the shape','Product of its length and width') `
    0 `
    'Perimeter ialah jumlah ukuran panjang mengelilingi sempadan luar suatu bentuk tertutup, tanpa mengira garis di bahagian dalam.' `
    'Perimeter is the total distance around the outer boundary of a closed shape, excluding any lines inside.' `
    'Kaedah 1: Kenal Pasti Sempadan Luar' 'Method 1: Identify Outer Boundary' @(
        (Make-Step 1 1 'Jejak tepi luar bentuk tertutup.' 'Trace the outer edge of the closed shape.' $d_poly $d_poly 'Sempadan Luar' 'Outer Boundary' 'Pagar luar sahaja' 'Outside fence only'),
        (Make-Step 1 2 'Abaikan garis pembahagi di dalam.' 'Ignore dividing lines inside.' $d_poly $d_poly 'Garis dalam ✗' 'Inner line ✗' 'Bukan perimeter' 'Not perimeter'),
        (Make-Step 1 3 'Jumlahkan semua panjang sisi luar.' 'Add all outer side lengths.' $d_poly $d_poly 'Jumlah sisi luar' 'Sum outer sides' 'Bukan hasil darab' 'Not multiplication'),
        (Make-Step 1 4 'Maka perimeter ialah jumlah panjang sempadan luar.' 'Thus perimeter is total outer boundary length.' $d_poly $d_poly '✓ Sempadan luar' '✓ Outer boundary' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Singkirkan Konsep Salah' 'Method 2: Eliminate Wrong Concepts' @(
        (Make-Step 2 1 'Luas mengukur permukaan dalaman, bukan lilitan.' 'Area measures inner surface, not boundary.' $d_poly $d_poly 'Luas = Dalam' 'Area = Inside' 'Singkirkan luas' 'Eliminate area'),
        (Make-Step 2 2 'Panjang × lebar ialah rumus luas.' 'Length × width is the area formula.' $d_poly $d_poly 'p × l = Luas' 'l × w = Area' 'Singkirkan darab' 'Eliminate product'),
        (Make-Step 2 3 'Garis dalam tidak disentuh oleh sempadan luar.' 'Inner lines are not on the outer edge.' $d_poly $d_poly 'Garis dalam ✗' 'Inner line ✗' 'Tolak garis dalam' 'Reject inner line'),
        (Make-Step 2 4 'Tinggal definisi tepat: jumlah sisi sempadan luar.' 'Correct definition: total outer boundary sides.' $d_poly $d_poly '✓ Jumlah luar' '✓ Outer total' 'Tepat' 'Exact')
    )))

# 02 (easy, 1)
$d_q2 = '<rect x="46" y="56" width="112" height="66" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="102" y1="56" x2="102" y2="122" stroke="#f87171" stroke-width="2" stroke-dasharray="4,3"/><text x="102" y="50" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">9 cm</text><text x="164" y="92" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">6 cm</text><text x="102" y="92" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="8.5" font-weight="700" fill="#fca5a5">6 cm</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-02' $L1_id $L1_bm $L1_en 'easy' `
    'Segi empat tepat 9 cm × 6 cm (garis tengah 6 cm)' 'Rectangle 9 cm × 6 cm (inner line 6 cm)' `
    'Sebuah segi empat tepat berukuran 9 cm panjang dan 6 cm lebar dibahagi dua oleh satu garis putus-putus 6 cm di tengah. Hitung perimeternya.' `
    'A rectangle measuring 9 cm long and 6 cm wide is split in half by a 6 cm dashed line inside. Calculate its perimeter.' `
    @('21 cm','30 cm','36 cm','42 cm') @('21 cm','30 cm','36 cm','42 cm') 1 `
    'Garis tengah 6 cm ialah garis dalaman dan tidak dikira. Perimeter = 9 + 6 + 9 + 6 = 30 cm.' `
    'The middle 6 cm line is interior and not counted. Perimeter = 9 + 6 + 9 + 6 = 30 cm.' `
    'Kaedah 1: Abaikan Garis Dalam' 'Method 1: Ignore Inner Line' @(
        (Make-Step 1 1 'Kenal pasti 4 sisi luar: 9, 6, 9, 6.' 'Identify 4 outer sides: 9, 6, 9, 6.' $d_q2 $d_q2 '9, 6, 9, 6' '9, 6, 9, 6' 'Abaikan garis merah' 'Ignore dashed line'),
        (Make-Step 1 2 'Jumlahkan dua panjang: 9 + 9 = 18.' 'Add length pair: 9 + 9 = 18.' $d_q2 $d_q2 '9 + 9 = 18' '9 + 9 = 18' 'Dua panjang' 'Two lengths'),
        (Make-Step 1 3 'Tambah dua lebar: 18 + 6 + 6 = 30 cm.' 'Add two widths: 18 + 6 + 6 = 30 cm.' $d_q2 $d_q2 '18 + 12 = 30 cm' '18 + 12 = 30 cm' 'Jumlah akhir' 'Final sum'),
        (Make-Step 1 4 'Perimeter ialah 30 cm.' 'Perimeter is 30 cm.' $d_q2 $d_q2 '✓ 30 cm' '✓ 30 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Rumus 2(p + l)' 'Method 2: Formula 2(l + w)' @(
        (Make-Step 2 1 'Guna p = 9 cm dan l = 6 cm sahaja.' 'Use l = 9 cm and w = 6 cm only.' $d_q2 $d_q2 'P = 2(9 + 6)' 'P = 2(9 + 6)' 'Rumus luar' 'Outer formula'),
        (Make-Step 2 2 'Tambah dalam kurungan: 9 + 6 = 15 cm.' 'Add inside bracket: 9 + 6 = 15 cm.' $d_q2 $d_q2 '2 × 15' '2 × 15' 'Separuh perimeter' 'Half perimeter'),
        (Make-Step 2 3 'Darab dengan 2: 2 × 15 = 30 cm.' 'Multiply by 2: 2 × 15 = 30 cm.' $d_q2 $d_q2 '30 cm' '30 cm' 'Hasil darab' 'Product'),
        (Make-Step 2 4 'Jawapannya 30 cm.' 'Answer is 30 cm.' $d_q2 $d_q2 '✓ 30 cm' '✓ 30 cm' 'Tepat' 'Exact')
    )))

# 03 (easy, 2)
$d_q3 = Svg-Tri '4.5 cm' '4.5 cm' '60 mm' $true
[void]$qs.Add((Make-Q 'sm-f1-p10a-03' $L1_id $L1_bm $L1_en 'easy' `
    'Segi tiga: 4.5 cm, 4.5 cm, 60 mm' 'Triangle: 4.5 cm, 4.5 cm, 60 mm' `
    'Tiga sisi sebuah segi tiga ialah 4.5 cm, 4.5 cm, dan 60 mm. Cari perimeter segi tiga itu dalam cm.' `
    'The three sides of a triangle are 4.5 cm, 4.5 cm, and 60 mm. Find its perimeter in cm.' `
    @('69 cm','12 cm','15 cm','150 cm') @('69 cm','12 cm','15 cm','150 cm') 2 `
    'Tukar 60 mm kepada cm: 60 ÷ 10 = 6 cm. Maka perimeter = 4.5 + 4.5 + 6 = 15 cm.' `
    'Convert 60 mm to cm: 60 ÷ 10 = 6 cm. Then perimeter = 4.5 + 4.5 + 6 = 15 cm.' `
    'Kaedah 1: Tukar mm ke cm Dahulu' 'Method 1: Convert mm to cm First' @(
        (Make-Step 1 1 '1 cm = 10 mm, jadi 60 mm = 60 ÷ 10.' '1 cm = 10 mm, so 60 mm = 60 ÷ 10.' $d_q3 $d_q3 '60 mm = 6 cm' '60 mm = 6 cm' 'Samakan unit' 'Match units'),
        (Make-Step 1 2 'Tambah dua sisi sama: 4.5 + 4.5 = 9 cm.' 'Add two equal sides: 4.5 + 4.5 = 9 cm.' $d_q3 $d_q3 '4.5 + 4.5 = 9' '4.5 + 4.5 = 9' 'Dua sisi' 'Two sides'),
        (Make-Step 1 3 'Tambah tapak 6 cm: 9 + 6 = 15 cm.' 'Add base 6 cm: 9 + 6 = 15 cm.' $d_q3 $d_q3 '9 + 6 = 15 cm' '9 + 6 = 15 cm' 'Jumlah cm' 'Total in cm'),
        (Make-Step 1 4 'Perimeter ialah 15 cm.' 'Perimeter is 15 cm.' $d_q3 $d_q3 '✓ 15 cm' '✓ 15 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Kira dalam mm, Tukar ke cm' 'Method 2: Add in mm, Convert to cm' @(
        (Make-Step 2 1 'Tukar 4.5 cm = 45 mm.' 'Convert 4.5 cm = 45 mm.' $d_q3 $d_q3 '4.5 cm = 45 mm' '4.5 cm = 45 mm' 'Darab 10' 'Multiply by 10'),
        (Make-Step 2 2 'Jumlah dalam mm: 45 + 45 + 60 = 150 mm.' 'Total in mm: 45 + 45 + 60 = 150 mm.' $d_q3 $d_q3 '150 mm' '150 mm' 'Tambah semua' 'Add all'),
        (Make-Step 2 3 'Tukar ke cm: 150 ÷ 10 = 15 cm.' 'Convert to cm: 150 ÷ 10 = 15 cm.' $d_q3 $d_q3 '150 ÷ 10 = 15 cm' '150 ÷ 10 = 15 cm' 'Bahagi 10' 'Divide by 10'),
        (Make-Step 2 4 'Jawapannya 15 cm.' 'Answer is 15 cm.' $d_q3 $d_q3 '✓ 15 cm' '✓ 15 cm' 'Tepat' 'Exact')
    )))

# 04 (easy, 3)
$d_q4 = Svg-Rect '2 m' '75 cm'
[void]$qs.Add((Make-Q 'sm-f1-p10a-04' $L1_id $L1_bm $L1_en 'easy' `
    'Meja: panjang 2 m, lebar 75 cm' 'Table: length 2 m, width 75 cm' `
    'Permukaan sebuah meja berbentuk segi empat tepat mempunyai panjang 2 m dan lebar 75 cm. Berapakah perimeternya dalam cm?' `
    'A rectangular tabletop has length 2 m and width 75 cm. What is its perimeter in cm?' `
    @('154 cm','275 cm','350 cm','550 cm') @('154 cm','275 cm','350 cm','550 cm') 3 `
    '2 m = 200 cm. Perimeter = 2(200 + 75) = 2(275) = 550 cm.' `
    '2 m = 200 cm. Perimeter = 2(200 + 75) = 2(275) = 550 cm.' `
    'Kaedah 1: Tukar Meter & Guna 2(p + l)' 'Method 1: Convert Metres & Use 2(l + w)' @(
        (Make-Step 1 1 'Tukar 2 m kepada cm: 2 × 100 = 200 cm.' 'Convert 2 m to cm: 2 × 100 = 200 cm.' $d_q4 $d_q4 '2 m = 200 cm' '2 m = 200 cm' '1 m = 100 cm' '1 m = 100 cm'),
        (Make-Step 1 2 'Tambah panjang dan lebar: 200 + 75 = 275.' 'Add length and width: 200 + 75 = 275.' $d_q4 $d_q4 '200 + 75 = 275' '200 + 75 = 275' 'Separuh perimeter' 'Half perimeter'),
        (Make-Step 1 3 'Darab 2: 2 × 275 = 550 cm.' 'Multiply by 2: 2 × 275 = 550 cm.' $d_q4 $d_q4 '2 × 275 = 550' '2 × 275 = 550' 'Semua 4 sisi' 'All 4 sides'),
        (Make-Step 1 4 'Perimeter meja ialah 550 cm.' 'Table perimeter is 550 cm.' $d_q4 $d_q4 '✓ 550 cm' '✓ 550 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Kira dalam Meter Dahulu' 'Method 2: Calculate in Metres First' @(
        (Make-Step 2 1 'Tukar 75 cm = 0.75 m.' 'Convert 75 cm = 0.75 m.' $d_q4 $d_q4 '75 cm = 0.75 m' '75 cm = 0.75 m' 'Bahagi 100' 'Divide by 100'),
        (Make-Step 2 2 'Perimeter = 2(2 + 0.75) = 5.5 m.' 'Perimeter = 2(2 + 0.75) = 5.5 m.' $d_q4 $d_q4 '2(2.75) = 5.5 m' '2(2.75) = 5.5 m' 'Dalam meter' 'In metres'),
        (Make-Step 2 3 'Tukar ke cm: 5.5 × 100 = 550 cm.' 'Convert to cm: 5.5 × 100 = 550 cm.' $d_q4 $d_q4 '5.5 × 100 = 550' '5.5 × 100 = 550' 'Darab 100' 'Multiply by 100'),
        (Make-Step 2 4 'Jawapannya 550 cm.' 'Answer is 550 cm.' $d_q4 $d_q4 '✓ 550 cm' '✓ 550 cm' 'Tepat' 'Exact')
    )))

# 05 (medium, 0)
$d_q5 = '<polygon points="48,120 76,56 128,56 156,120" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="50" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">0.4 km</text><text x="148" y="88" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">350 m</text><text x="102" y="136" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">650 m</text><text x="56" y="88" text-anchor="end" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">0.3 km</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-05' $L1_id $L1_bm $L1_en 'medium' `
    'Laluan 4 sisi: 0.4 km, 350 m, 650 m, 0.3 km' '4-sided trail: 0.4 km, 350 m, 650 m, 0.3 km' `
    'Sebuah taman berbentuk sisi empat mempunyai empat sisi luar berukuran 0.4 km, 350 m, 650 m, dan 0.3 km. Hitung perimeter taman itu dalam km.' `
    'A quadrilateral park has four outer sides measuring 0.4 km, 350 m, 650 m, and 0.3 km. Calculate the park perimeter in km.' `
    @('1.7 km','1.0 km','17 km','1000.7 km') @('1.7 km','1.0 km','17 km','1000.7 km') 0 `
    '350 m + 650 m = 1000 m = 1.0 km. Tambah 0.4 km + 0.3 km = 0.7 km. Jumlah = 1.0 + 0.7 = 1.7 km.' `
    '350 m + 650 m = 1000 m = 1.0 km. Add 0.4 km + 0.3 km = 0.7 km. Total = 1.0 + 0.7 = 1.7 km.' `
    'Kaedah 1: Tukar Semua ke km' 'Method 1: Convert All to km' @(
        (Make-Step 1 1 '350 m = 0.35 km dan 650 m = 0.65 km.' '350 m = 0.35 km and 650 m = 0.65 km.' $d_q5 $d_q5 '0.35 &amp; 0.65 km' '0.35 &amp; 0.65 km' 'Bahagi 1000' 'Divide by 1000'),
        (Make-Step 1 2 'Tambah pasangan meter: 0.35 + 0.65 = 1.0 km.' 'Add metre pair: 0.35 + 0.65 = 1.0 km.' $d_q5 $d_q5 '0.35 + 0.65 = 1.0' '0.35 + 0.65 = 1.0' 'Pasangan 1' 'Pair 1'),
        (Make-Step 1 3 'Tambah baki: 1.0 + 0.4 + 0.3 = 1.7 km.' 'Add remaining: 1.0 + 0.4 + 0.3 = 1.7 km.' $d_q5 $d_q5 '1.0 + 0.7 = 1.7 km' '1.0 + 0.7 = 1.7 km' 'Jumlah akhir' 'Final sum'),
        (Make-Step 1 4 'Perimeter taman ialah 1.7 km.' 'Park perimeter is 1.7 km.' $d_q5 $d_q5 '✓ 1.7 km' '✓ 1.7 km' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Kira dalam Meter Dahulu' 'Method 2: Calculate in Metres First' @(
        (Make-Step 2 1 '0.4 km = 400 m dan 0.3 km = 300 m.' '0.4 km = 400 m and 0.3 km = 300 m.' $d_q5 $d_q5 '400 m &amp; 300 m' '400 m &amp; 300 m' 'Darab 1000' 'Multiply by 1000'),
        (Make-Step 2 2 'Tambah semua meter: 400 + 350 + 650 + 300.' 'Add all metres: 400 + 350 + 650 + 300.' $d_q5 $d_q5 'Jumlah = 1700 m' 'Total = 1700 m' 'Dalam meter' 'In metres'),
        (Make-Step 2 3 'Tukar ke km: 1700 ÷ 1000 = 1.7 km.' 'Convert to km: 1700 ÷ 1000 = 1.7 km.' $d_q5 $d_q5 '1700 ÷ 1000 = 1.7' '1700 ÷ 1000 = 1.7' 'Bahagi 1000' 'Divide by 1000'),
        (Make-Step 2 4 'Jawapannya 1.7 km.' 'Answer is 1.7 km.' $d_q5 $d_q5 '✓ 1.7 km' '✓ 1.7 km' 'Tepat' 'Exact')
    )))

# 06 (medium, 1)
$d_q6 = '<polygon points="48,54 156,54 156,124 48,124" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="48" y1="54" x2="156" y2="124" stroke="#f87171" stroke-width="2" stroke-dasharray="4,3"/><text x="102" y="48" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">12 cm</text><text x="163" y="92" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">5 cm</text><text x="102" y="84" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="8.5" font-weight="700" fill="#fca5a5">13 cm</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-06' $L1_id $L1_bm $L1_en 'medium' `
    'Dua segi tiga bersudut tegak dicantum (pepenjuru 13 cm)' 'Two right triangles joined (diagonal 13 cm)' `
    'Dua segi tiga bersudut tegak yang masing-masing bersisi 5 cm, 12 cm, dan 13 cm dicantumkan pada sisi 13 cm untuk membentuk sebuah segi empat tepat. Hitung perimeter segi empat tepat itu.' `
    'Two right-angled triangles with sides 5 cm, 12 cm, and 13 cm are joined along their 13 cm sides to form a rectangle. Calculate the rectangle perimeter.' `
    @('60 cm','34 cm','47 cm','26 cm') @('60 cm','34 cm','47 cm','26 cm') 1 `
    'Sisi 13 cm menjadi pepenjuru di dalam segi empat tepat dan tidak dikira. Perimeter luar = 2(12 + 5) = 34 cm.' `
    'The 13 cm edge becomes an interior diagonal and is excluded. Outer perimeter = 2(12 + 5) = 34 cm.' `
    'Kaedah 1: Tolak Dua Kali Sisi Cantuman' 'Method 1: Subtract Twice Joined Edge' @(
        (Make-Step 1 1 'Perimeter satu segi tiga = 5 + 12 + 13 = 30.' 'One triangle perimeter = 5 + 12 + 13 = 30.' $d_q6 $d_q6 'P1 = 30 cm' 'P1 = 30 cm' 'Satu segi tiga' 'One triangle'),
        (Make-Step 1 2 'Dua segi tiga berasingan: 30 + 30 = 60 cm.' 'Two separate triangles: 30 + 30 = 60 cm.' $d_q6 $d_q6 '2 × 30 = 60 cm' '2 × 30 = 60 cm' 'Sebelum cantum' 'Before joining'),
        (Make-Step 1 3 'Tolak 2 × 13 cm (sisi dalam): 60 − 26 = 34 cm.' 'Subtract 2 × 13 cm (inside): 60 − 26 = 34 cm.' $d_q6 $d_q6 '60 − 26 = 34 cm' '60 − 26 = 34 cm' 'Buang cantuman' 'Remove joined'),
        (Make-Step 1 4 'Perimeter ialah 34 cm.' 'Perimeter is 34 cm.' $d_q6 $d_q6 '✓ 34 cm' '✓ 34 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Guna Dimensi Segi Empat Tepat' 'Method 2: Use Rectangle Dimensions' @(
        (Make-Step 2 1 'Sisi luar segi empat tepat ialah 12 cm dan 5 cm.' 'Outer rectangle sides are 12 cm and 5 cm.' $d_q6 $d_q6 'p = 12, l = 5' 'l = 12, w = 5' 'Abaikan pepenjuru' 'Ignore diagonal'),
        (Make-Step 2 2 'Tambah panjang dan lebar: 12 + 5 = 17 cm.' 'Add length and width: 12 + 5 = 17 cm.' $d_q6 $d_q6 '12 + 5 = 17' '12 + 5 = 17' 'Separuh perimeter' 'Half perimeter'),
        (Make-Step 2 3 'Darab 2: 2 × 17 = 34 cm.' 'Multiply by 2: 2 × 17 = 34 cm.' $d_q6 $d_q6 '2 × 17 = 34 cm' '2 × 17 = 34 cm' 'Semua 4 sisi' 'All 4 sides'),
        (Make-Step 2 4 'Jawapannya 34 cm.' 'Answer is 34 cm.' $d_q6 $d_q6 '✓ 34 cm' '✓ 34 cm' 'Tepat' 'Exact')
    )))

# 07 (medium, 2)
$d_q7 = Svg-Square '1 m 25 cm'
[void]$qs.Add((Make-Q 'sm-f1-p10a-07' $L1_id $L1_bm $L1_en 'medium' `
    'Bingkai segi empat sama bersisi 1 m 25 cm' 'Square frame of side 1 m 25 cm' `
    'Sebuah bingkai papan kenyataan berbentuk segi empat sama mempunyai panjang sisi 1 m 25 cm. Hitung perimeternya dalam meter.' `
    'A square noticeboard frame has a side length of 1 m 25 cm. Calculate its perimeter in metres.' `
    @('4.25 m','2.5 m','5.0 m','500 m') @('4.25 m','2.5 m','5.0 m','500 m') 2 `
    '1 m 25 cm = 1.25 m. Perimeter segi empat sama = 4 × 1.25 m = 5.0 m.' `
    '1 m 25 cm = 1.25 m. Perimeter of square = 4 × 1.25 m = 5.0 m.' `
    'Kaedah 1: Tukar ke Perpuluhan Meter' 'Method 1: Convert to Decimal Metres' @(
        (Make-Step 1 1 '25 cm = 0.25 m, jadi sisi = 1.25 m.' '25 cm = 0.25 m, so side = 1.25 m.' $d_q7 $d_q7 's = 1.25 m' 's = 1.25 m' 'Dalam meter' 'In metres'),
        (Make-Step 1 2 'Segi empat sama ada 4 sisi sama: 4 × 1.25.' 'Square has 4 equal sides: 4 × 1.25.' $d_q7 $d_q7 'P = 4 × 1.25' 'P = 4 × 1.25' 'Rumus 4s' 'Formula 4s'),
        (Make-Step 1 3 '4 × 1 = 4 dan 4 × 0.25 = 1 → 4 + 1 = 5.0 m.' '4 × 1 = 4 and 4 × 0.25 = 1 → 4 + 1 = 5.0 m.' $d_q7 $d_q7 '4 + 1 = 5.0 m' '4 + 1 = 5.0 m' 'Hasil darab' 'Product'),
        (Make-Step 1 4 'Perimeter bingkai ialah 5.0 m.' 'Frame perimeter is 5.0 m.' $d_q7 $d_q7 '✓ 5.0 m' '✓ 5.0 m' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Kira dalam cm, Tukar ke m' 'Method 2: Calculate in cm, Convert to m' @(
        (Make-Step 2 1 '1 m 25 cm = 125 cm.' '1 m 25 cm = 125 cm.' $d_q7 $d_q7 's = 125 cm' 's = 125 cm' 'Dalam cm' 'In cm'),
        (Make-Step 2 2 'Darab 4: 4 × 125 = 500 cm.' 'Multiply by 4: 4 × 125 = 500 cm.' $d_q7 $d_q7 '4 × 125 = 500 cm' '4 × 125 = 500 cm' 'Jumlah cm' 'Total cm'),
        (Make-Step 2 3 'Tukar ke meter: 500 ÷ 100 = 5.0 m.' 'Convert to metres: 500 ÷ 100 = 5.0 m.' $d_q7 $d_q7 '500 ÷ 100 = 5.0 m' '500 ÷ 100 = 5.0 m' 'Bahagi 100' 'Divide by 100'),
        (Make-Step 2 4 'Jawapannya 5.0 m.' 'Answer is 5.0 m.' $d_q7 $d_q7 '✓ 5.0 m' '✓ 5.0 m' 'Tepat' 'Exact')
    )))

# Ladder 2: perimeter-bentuk-asas (08..14)
$L2_id = 'perimeter-bentuk-asas'
$L2_bm = 'Tangga 2: Perimeter Bentuk Asas & Poligon Sekata'
$L2_en = 'Step 2: Basic Shapes & Regular Polygons'

# 08 (easy, 3)
$d_q8 = '<polygon points="102,48 154,87 102,126 50,87" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="125" y1="62" x2="132" y2="71" stroke="#fde68a" stroke-width="1.8"/><line x1="79" y1="62" x2="72" y2="71" stroke="#fde68a" stroke-width="1.8"/><line x1="125" y1="104" x2="132" y2="112" stroke="#fde68a" stroke-width="1.8"/><line x1="79" y1="104" x2="72" y2="112" stroke="#fde68a" stroke-width="1.8"/><text x="140" y="68" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#fde68a">8.5 cm</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-08' $L2_id $L2_bm $L2_en 'easy' `
    'Rombus bersisi 8.5 cm' 'Rhombus of side 8.5 cm' `
    'Sebuah rombus mempunyai panjang sisi 8.5 cm. Hitung perimeternya.' `
    'A rhombus has a side length of 8.5 cm. Calculate its perimeter.' `
    @('17 cm','25.5 cm','32 cm','34 cm') @('17 cm','25.5 cm','32 cm','34 cm') 3 `
    'Keempat-empat sisi rombus adalah sama panjang. Perimeter = 4 × 8.5 = 34 cm.' `
    'All four sides of a rhombus are equal. Perimeter = 4 × 8.5 = 34 cm.' `
    'Kaedah 1: Rumus 4 × s' 'Method 1: Formula 4 × s' @(
        (Make-Step 1 1 'Rombus mempunyai 4 sisi sama panjang.' 'A rhombus has 4 equal sides.' $d_q8 $d_q8 'P = 4 × s' 'P = 4 × s' 'Sifat rombus' 'Rhombus property'),
        (Make-Step 1 2 'Gantikan s = 8.5 cm: 4 × 8.5.' 'Substitute s = 8.5 cm: 4 × 8.5.' $d_q8 $d_q8 '4 × 8.5' '4 × 8.5' 'Darab 4' 'Multiply by 4'),
        (Make-Step 1 3 '4 × 8 = 32 dan 4 × 0.5 = 2 → 32 + 2 = 34.' '4 × 8 = 32 and 4 × 0.5 = 2 → 32 + 2 = 34.' $d_q8 $d_q8 '32 + 2 = 34 cm' '32 + 2 = 34 cm' 'Jumlah tepat' 'Exact product'),
        (Make-Step 1 4 'Perimeter rombus ialah 34 cm.' 'Rhombus perimeter is 34 cm.' $d_q8 $d_q8 '✓ 34 cm' '✓ 34 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Tambah Berpasangan' 'Method 2: Add in Pairs' @(
        (Make-Step 2 1 'Dua sisi pertama: 8.5 + 8.5 = 17 cm.' 'First two sides: 8.5 + 8.5 = 17 cm.' $d_q8 $d_q8 '8.5 + 8.5 = 17' '8.5 + 8.5 = 17' 'Pasangan 1' 'Pair 1'),
        (Make-Step 2 2 'Dua sisi lagi juga berjumlah 17 cm.' 'Other two sides also total 17 cm.' $d_q8 $d_q8 '17 + 17' '17 + 17' 'Pasangan 2' 'Pair 2'),
        (Make-Step 2 3 '17 + 17 = 34 cm.' '17 + 17 = 34 cm.' $d_q8 $d_q8 '34 cm' '34 cm' 'Jumlah' 'Sum'),
        (Make-Step 2 4 'Jawapannya 34 cm.' 'Answer is 34 cm.' $d_q8 $d_q8 '✓ 34 cm' '✓ 34 cm' 'Tepat' 'Exact')
    )))

# 09 (easy, 0)
$d_q9 = '<polygon points="102,48 136,76 102,130 68,76" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="128" y="60" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">6 cm</text><text x="128" y="110" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">10 cm</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-09' $L2_id $L2_bm $L2_en 'easy' `
    'Lelayang: sisi bersebelahan 6 cm dan 10 cm' 'Kite: adjacent sides 6 cm and 10 cm' `
    'Sebuah lelayang mempunyai sepasang sisi pendek berukuran 6 cm dan sepasang sisi panjang berukuran 10 cm. Hitung perimeternya.' `
    'A kite has a pair of short sides measuring 6 cm and a pair of long sides measuring 10 cm. Calculate its perimeter.' `
    @('32 cm','16 cm','26 cm','60 cm') @('32 cm','16 cm','26 cm','60 cm') 0 `
    'Lelayang mempunyai 2 sisi 6 cm dan 2 sisi 10 cm. Perimeter = 2(6 + 10) = 32 cm.' `
    'A kite has two 6 cm sides and two 10 cm sides. Perimeter = 2(6 + 10) = 32 cm.' `
    'Kaedah 1: Rumus 2(a + b)' 'Method 1: Formula 2(a + b)' @(
        (Make-Step 1 1 'Lelayang ada 2 pasang sisi bersebelahan sama.' 'Kite has 2 pairs of equal adjacent sides.' $d_q9 $d_q9 'P = 2(6 + 10)' 'P = 2(6 + 10)' 'Sifat lelayang' 'Kite property'),
        (Make-Step 1 2 'Tambah sepasang sisi: 6 + 10 = 16 cm.' 'Add one pair: 6 + 10 = 16 cm.' $d_q9 $d_q9 '6 + 10 = 16' '6 + 10 = 16' 'Separuh lilitan' 'Half perimeter'),
        (Make-Step 1 3 'Darab 2: 2 × 16 = 32 cm.' 'Multiply by 2: 2 × 16 = 32 cm.' $d_q9 $d_q9 '2 × 16 = 32 cm' '2 × 16 = 32 cm' 'Keempat-empat sisi' 'All 4 sides'),
        (Make-Step 1 4 'Perimeter lelayang ialah 32 cm.' 'Kite perimeter is 32 cm.' $d_q9 $d_q9 '✓ 32 cm' '✓ 32 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Tambah Keempat-empat Sisi' 'Method 2: Add All Four Sides' @(
        (Make-Step 2 1 'Senaraikan sisi: 6, 6, 10, 10.' 'List sides: 6, 6, 10, 10.' $d_q9 $d_q9 '6 + 6 + 10 + 10' '6 + 6 + 10 + 10' 'Empat sisi' 'Four sides'),
        (Make-Step 2 2 'Dua sisi pendek: 6 + 6 = 12 cm.' 'Two short sides: 6 + 6 = 12 cm.' $d_q9 $d_q9 '6 + 6 = 12' '6 + 6 = 12' 'Pasangan pendek' 'Short pair'),
        (Make-Step 2 3 'Tambah dua sisi panjang: 12 + 20 = 32 cm.' 'Add two long sides: 12 + 20 = 32 cm.' $d_q9 $d_q9 '12 + 20 = 32 cm' '12 + 20 = 32 cm' 'Jumlah' 'Sum'),
        (Make-Step 2 4 'Jawapannya 32 cm.' 'Answer is 32 cm.' $d_q9 $d_q9 '✓ 32 cm' '✓ 32 cm' 'Tepat' 'Exact')
    )))

# 10 (easy, 1)
$d_q10 = Svg-RegPoly 'n = 6' 's = 7 cm'
[void]$qs.Add((Make-Q 'sm-f1-p10a-10' $L2_id $L2_bm $L2_en 'easy' `
    'Heksagon sekata bersisi 7 cm' 'Regular hexagon of side 7 cm' `
    'Hitung perimeter sebuah heksagon sekata yang panjang setiap sisinya ialah 7 cm.' `
    'Calculate the perimeter of a regular hexagon whose side length is 7 cm.' `
    @('35 cm','42 cm','49 cm','56 cm') @('35 cm','42 cm','49 cm','56 cm') 1 `
    'Heksagon mempunyai 6 sisi sama panjang. Perimeter = 6 × 7 = 42 cm.' `
    'A hexagon has 6 equal sides. Perimeter = 6 × 7 = 42 cm.' `
    'Kaedah 1: Rumus P = n × s' 'Method 1: Formula P = n × s' @(
        (Make-Step 1 1 'Heksagon sekata mempunyai n = 6 sisi sama.' 'Regular hexagon has n = 6 equal sides.' $d_q10 $d_q10 'n = 6, s = 7' 'n = 6, s = 7' '6 sisi sama' '6 equal sides'),
        (Make-Step 1 2 'Bentuk darab: P = 6 × 7.' 'Set product: P = 6 × 7.' $d_q10 $d_q10 'P = 6 × 7' 'P = 6 × 7' 'Rumus poligon' 'Polygon formula'),
        (Make-Step 1 3 '6 × 7 = 42 cm.' '6 × 7 = 42 cm.' $d_q10 $d_q10 '42 cm' '42 cm' 'Hasil darab' 'Product'),
        (Make-Step 1 4 'Perimeter heksagon ialah 42 cm.' 'Hexagon perimeter is 42 cm.' $d_q10 $d_q10 '✓ 42 cm' '✓ 42 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Kumpul 3 Pasangan' 'Method 2: Group 3 Pairs' @(
        (Make-Step 2 1 'Sepasang sisi = 7 + 7 = 14 cm.' 'One pair of sides = 7 + 7 = 14 cm.' $d_q10 $d_q10 '7 + 7 = 14' '7 + 7 = 14' '2 sisi' '2 sides'),
        (Make-Step 2 2 '6 sisi terdiri daripada 3 pasangan.' '6 sides form 3 pairs.' $d_q10 $d_q10 '3 × 14' '3 × 14' '3 pasangan' '3 pairs'),
        (Make-Step 2 3 '14 + 14 + 14 = 42 cm.' '14 + 14 + 14 = 42 cm.' $d_q10 $d_q10 '42 cm' '42 cm' 'Jumlah' 'Sum'),
        (Make-Step 2 4 'Jawapannya 42 cm.' 'Answer is 42 cm.' $d_q10 $d_q10 '✓ 42 cm' '✓ 42 cm' 'Tepat' 'Exact')
    )))

# 11 (easy, 2)
$d_q11 = Svg-RegPoly 'n = 8' 's = 4.5 cm'
[void]$qs.Add((Make-Q 'sm-f1-p10a-11' $L2_id $L2_bm $L2_en 'easy' `
    'Oktagon sekata bersisi 4.5 cm' 'Regular octagon of side 4.5 cm' `
    'Sebuah papan tanda berbentuk oktagon sekata mempunyai panjang sisi 4.5 cm. Berapakah perimeternya?' `
    'A regular octagon sign has a side length of 4.5 cm. What is its perimeter?' `
    @('27 cm','32 cm','36 cm','40.5 cm') @('27 cm','32 cm','36 cm','40.5 cm') 2 `
    'Oktagon mempunyai 8 sisi sama panjang. Perimeter = 8 × 4.5 = 36 cm.' `
    'An octagon has 8 equal sides. Perimeter = 8 × 4.5 = 36 cm.' `
    'Kaedah 1: Rumus P = n × s' 'Method 1: Formula P = n × s' @(
        (Make-Step 1 1 'Oktagon sekata mempunyai n = 8 sisi sama.' 'Regular octagon has n = 8 equal sides.' $d_q11 $d_q11 'n = 8, s = 4.5' 'n = 8, s = 4.5' '8 sisi sama' '8 equal sides'),
        (Make-Step 1 2 'P = 8 × 4.5.' 'P = 8 × 4.5.' $d_q11 $d_q11 'P = 8 × 4.5' 'P = 8 × 4.5' 'Darab 8' 'Multiply by 8'),
        (Make-Step 1 3 '8 × 4 = 32 dan 8 × 0.5 = 4 → 32 + 4 = 36.' '8 × 4 = 32 and 8 × 0.5 = 4 → 32 + 4 = 36.' $d_q11 $d_q11 '32 + 4 = 36 cm' '32 + 4 = 36 cm' 'Jumlah tepat' 'Exact product'),
        (Make-Step 1 4 'Perimeter oktagon ialah 36 cm.' 'Octagon perimeter is 36 cm.' $d_q11 $d_q11 '✓ 36 cm' '✓ 36 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Gandakan Berulang (×2 ×2 ×2)' 'Method 2: Repeated Doubling (×2 ×2 ×2)' @(
        (Make-Step 2 1 '2 sisi = 4.5 × 2 = 9 cm.' '2 sides = 4.5 × 2 = 9 cm.' $d_q11 $d_q11 '2s = 9 cm' '2s = 9 cm' 'Ganda 1' 'Double 1'),
        (Make-Step 2 2 '4 sisi = 9 × 2 = 18 cm.' '4 sides = 9 × 2 = 18 cm.' $d_q11 $d_q11 '4s = 18 cm' '4s = 18 cm' 'Ganda 2' 'Double 2'),
        (Make-Step 2 3 '8 sisi = 18 × 2 = 36 cm.' '8 sides = 18 × 2 = 36 cm.' $d_q11 $d_q11 '8s = 36 cm' '8s = 36 cm' 'Ganda 3' 'Double 3'),
        (Make-Step 2 4 'Jawapannya 36 cm.' 'Answer is 36 cm.' $d_q11 $d_q11 '✓ 36 cm' '✓ 36 cm' 'Tepat' 'Exact')
    )))

# 12 (medium, 3)
$d_q12 = '<polygon points="62,56 146,56 130,122 46,122" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="104" y="50" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">14 cm</text><text x="148" y="92" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">9 cm</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-12' $L2_id $L2_bm $L2_en 'medium' `
    'Segi empat selari: sisi 14 cm dan 9 cm (tinggi 7 cm)' 'Parallelogram: sides 14 cm and 9 cm (height 7 cm)' `
    'Sebuah segi empat selari mempunyai sisi berturutan 14 cm dan 9 cm, manakala tinggi serenjangnya ialah 7 cm. Hitung perimeter segi empat selari itu.' `
    'A parallelogram has adjacent sides of 14 cm and 9 cm, while its perpendicular height is 7 cm. Calculate its perimeter.' `
    @('42 cm','23 cm','37 cm','46 cm') @('42 cm','23 cm','37 cm','46 cm') 3 `
    'Tinggi serenjang 7 cm bukan sisi luar. Gunakan sisi luar 14 cm dan 9 cm sahaja: P = 2(14 + 9) = 46 cm.' `
    'The 7 cm perpendicular height is not an outer side. Use outer sides 14 cm and 9 cm only: P = 2(14 + 9) = 46 cm.' `
    'Kaedah 1: Abaikan Tinggi Serenjang' 'Method 1: Ignore Perpendicular Height' @(
        (Make-Step 1 1 'Tinggi 7 cm ialah garis dalam, bukan sisi luar.' 'Height 7 cm is inside, not an outer side.' $d_q12 $d_q12 'Sisi: 14 &amp; 9 cm' 'Sides: 14 &amp; 9 cm' 'Tinggi 7 cm ✗' 'Height 7 cm ✗'),
        (Make-Step 1 2 'Tambah sepasang sisi: 14 + 9 = 23 cm.' 'Add one pair: 14 + 9 = 23 cm.' $d_q12 $d_q12 '14 + 9 = 23' '14 + 9 = 23' 'Separuh lilitan' 'Half perimeter'),
        (Make-Step 1 3 'Darab 2: 2 × 23 = 46 cm.' 'Multiply by 2: 2 × 23 = 46 cm.' $d_q12 $d_q12 '2 × 23 = 46 cm' '2 × 23 = 46 cm' '4 sisi luar' '4 outer sides'),
        (Make-Step 1 4 'Perimeter ialah 46 cm.' 'Perimeter is 46 cm.' $d_q12 $d_q12 '✓ 46 cm' '✓ 46 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Tambah Sisi Bertentangan' 'Method 2: Add Opposite Sides' @(
        (Make-Step 2 1 'Dua sisi selari panjang: 14 + 14 = 28 cm.' 'Two long parallel sides: 14 + 14 = 28 cm.' $d_q12 $d_q12 '14 + 14 = 28' '14 + 14 = 28' 'Tapak &amp; atas' 'Base &amp; top'),
        (Make-Step 2 2 'Dua sisi condong: 9 + 9 = 18 cm.' 'Two slanted sides: 9 + 9 = 18 cm.' $d_q12 $d_q12 '9 + 9 = 18' '9 + 9 = 18' 'Kiri &amp; kanan' 'Left &amp; right'),
        (Make-Step 2 3 '28 + 18 = 46 cm.' '28 + 18 = 46 cm.' $d_q12 $d_q12 '28 + 18 = 46 cm' '28 + 18 = 46 cm' 'Jumlah' 'Sum'),
        (Make-Step 2 4 'Jawapannya 46 cm.' 'Answer is 46 cm.' $d_q12 $d_q12 '✓ 46 cm' '✓ 46 cm' 'Tepat' 'Exact')
    )))

# 13 (medium, 0)
$d_q13 = '<polygon points="64,56 140,56 160,122 44,122" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="50" y1="86" x2="58" y2="91" stroke="#fde68a" stroke-width="1.8"/><line x1="154" y1="86" x2="146" y2="91" stroke="#fde68a" stroke-width="1.8"/><text x="102" y="50" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">9 cm</text><text x="102" y="138" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">15 cm</text><text x="157" y="88" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">7 cm</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-13' $L2_id $L2_bm $L2_en 'medium' `
    'Trapezium sama kaki: selari 9 cm & 15 cm, condong 7 cm' 'Isosceles trapezium: parallel 9 cm & 15 cm, slant 7 cm' `
    'Sebuah trapezium sama kaki mempunyai dua sisi selari berukuran 9 cm dan 15 cm. Jika satu sisi condongnya ialah 7 cm, hitung perimeter trapezium itu.' `
    'An isosceles trapezium has two parallel sides measuring 9 cm and 15 cm. If one slanted side is 7 cm, calculate its perimeter.' `
    @('38 cm','31 cm','45 cm','36 cm') @('38 cm','31 cm','45 cm','36 cm') 0 `
    'Trapezium sama kaki mempunyai kedua-dua sisi condong yang sama panjang (7 cm dan 7 cm). Perimeter = 9 + 15 + 7 + 7 = 38 cm.' `
    'An isosceles trapezium has two equal slanted sides (7 cm and 7 cm). Perimeter = 9 + 15 + 7 + 7 = 38 cm.' `
    'Kaedah 1: Kenal Pasti Kedua-dua Sisi Condong' 'Method 1: Identify Both Slanted Sides' @(
        (Make-Step 1 1 'Kedua-dua sisi condong sama: 7 cm dan 7 cm.' 'Both slanted sides are equal: 7 cm and 7 cm.' $d_q13 $d_q13 'Condong: 7 &amp; 7' 'Slant: 7 &amp; 7' 'Sama kaki' 'Isosceles'),
        (Make-Step 1 2 'Tambah sisi selari: 9 + 15 = 24 cm.' 'Add parallel sides: 9 + 15 = 24 cm.' $d_q13 $d_q13 '9 + 15 = 24' '9 + 15 = 24' 'Atas &amp; bawah' 'Top &amp; bottom'),
        (Make-Step 1 3 'Tambah dua sisi condong: 24 + 14 = 38 cm.' 'Add both slanted sides: 24 + 14 = 38 cm.' $d_q13 $d_q13 '24 + 14 = 38 cm' '24 + 14 = 38 cm' 'Jumlah akhir' 'Final sum'),
        (Make-Step 1 4 'Perimeter trapezium ialah 38 cm.' 'Trapezium perimeter is 38 cm.' $d_q13 $d_q13 '✓ 38 cm' '✓ 38 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Tambah Ikut Arah Jam' 'Method 2: Add Clockwise' @(
        (Make-Step 2 1 'Mula dari atas ke kanan: 9 + 7 = 16 cm.' 'Start top to right: 9 + 7 = 16 cm.' $d_q13 $d_q13 '9 + 7 = 16' '9 + 7 = 16' '2 sisi' '2 sides'),
        (Make-Step 2 2 'Tambah tapak bawah: 16 + 15 = 31 cm.' 'Add bottom base: 16 + 15 = 31 cm.' $d_q13 $d_q13 '16 + 15 = 31' '16 + 15 = 31' '3 sisi' '3 sides'),
        (Make-Step 2 3 'Tambah sisi kiri (7 cm): 31 + 7 = 38 cm.' 'Add left side (7 cm): 31 + 7 = 38 cm.' $d_q13 $d_q13 '31 + 7 = 38 cm' '31 + 7 = 38 cm' 'Semua 4 sisi' 'All 4 sides'),
        (Make-Step 2 4 'Jawapannya 38 cm.' 'Answer is 38 cm.' $d_q13 $d_q13 '✓ 38 cm' '✓ 38 cm' 'Tepat' 'Exact')
    )))

# 14 (medium, 1)
$d_q14 = Svg-Tri '2x' '2x' 'x'
[void]$qs.Add((Make-Q 'sm-f1-p10a-14' $L2_id $L2_bm $L2_en 'medium' `
    'Segi tiga sama kaki: tapak 8 cm, sisi sama 2 × tapak' 'Isosceles triangle: base 8 cm, equal side 2 × base' `
    'Tapak sebuah segi tiga sama kaki ialah 8 cm. Panjang setiap sisi yang sama ialah dua kali panjang tapaknya. Cari perimeter segi tiga itu.' `
    'The base of an isosceles triangle is 8 cm. Each equal side is twice as long as the base. Find the triangle perimeter.' `
    @('24 cm','40 cm','32 cm','48 cm') @('24 cm','40 cm','32 cm','48 cm') 1 `
    'Setiap sisi sama = 2 × 8 = 16 cm. Perimeter = 16 + 16 + 8 = 40 cm.' `
    'Each equal side = 2 × 8 = 16 cm. Perimeter = 16 + 16 + 8 = 40 cm.' `
    'Kaedah 1: Cari Panjang Sisi Sama Dahulu' 'Method 1: Find Equal Side Length First' @(
        (Make-Step 1 1 'Sisi sama = 2 × tapak = 2 × 8 = 16 cm.' 'Equal side = 2 × base = 2 × 8 = 16 cm.' $d_q14 $d_q14 'Sisi = 16 cm' 'Side = 16 cm' 'Dua kali tapak' 'Twice base'),
        (Make-Step 1 2 'Tambah dua sisi sama: 16 + 16 = 32 cm.' 'Add two equal sides: 16 + 16 = 32 cm.' $d_q14 $d_q14 '16 + 16 = 32' '16 + 16 = 32' 'Dua kaki' 'Two legs'),
        (Make-Step 1 3 'Tambah tapak 8 cm: 32 + 8 = 40 cm.' 'Add 8 cm base: 32 + 8 = 40 cm.' $d_q14 $d_q14 '32 + 8 = 40 cm' '32 + 8 = 40 cm' 'Jumlah akhir' 'Final sum'),
        (Make-Step 1 4 'Perimeter ialah 40 cm.' 'Perimeter is 40 cm.' $d_q14 $d_q14 '✓ 40 cm' '✓ 40 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Guna Nisbah Bahagian Tapak' 'Method 2: Use Base Unit Parts' @(
        (Make-Step 2 1 'Tapak = 1 bahagian, setiap kaki = 2 bahagian.' 'Base = 1 part, each leg = 2 parts.' $d_q14 $d_q14 '1 + 2 + 2 = 5 bhg' '1 + 2 + 2 = 5 parts' 'Jumlah bahagian' 'Total parts'),
        (Make-Step 2 2 '1 bahagian bernilai 8 cm.' '1 part equals 8 cm.' $d_q14 $d_q14 '5 × 8 cm' '5 × 8 cm' 'Darab 8 cm' 'Multiply by 8 cm'),
        (Make-Step 2 3 '5 × 8 = 40 cm.' '5 × 8 = 40 cm.' $d_q14 $d_q14 '40 cm' '40 cm' 'Hasil darab' 'Product'),
        (Make-Step 2 4 'Jawapannya 40 cm.' 'Answer is 40 cm.' $d_q14 $d_q14 '✓ 40 cm' '✓ 40 cm' 'Tepat' 'Exact')
    )))

# Ladder 3: perimeter-bentuk-gabungan (15..21)
$L3_id = 'perimeter-bentuk-gabungan'
$L3_bm = 'Tangga 3: Perimeter Bentuk Gabungan'
$L3_en = 'Step 3: Composite Shapes Perimeter'

# 15 (easy, 2)
$d_q15 = Svg-LShape '12 cm' '9 cm' '5 cm' '4 cm' '?' '?'
$d_q15a = Svg-LShape '12 cm' '9 cm' '5 cm' '4 cm' '7 cm' '5 cm'
[void]$qs.Add((Make-Q 'sm-f1-p10a-15' $L3_id $L3_bm $L3_en 'easy' `
    'Bentuk-L: tapak 12 cm, kiri 9 cm, atas 5 cm, kanan 4 cm' 'L-shape: base 12 cm, left 9 cm, top 5 cm, right 4 cm' `
    'Sebuah bentuk-L mempunyai tapak bawah 12 cm, tinggi kiri 9 cm, bahagian atas 5 cm, dan tinggi kanan 4 cm. Hitung perimeter bentuk-L itu.' `
    'An L-shape has a bottom base of 12 cm, left height 9 cm, top edge 5 cm, and right height 4 cm. Calculate its perimeter.' `
    @('30 cm','37 cm','42 cm','46 cm') @('30 cm','37 cm','42 cm','46 cm') 2 `
    'Sisi hilang mendatar = 12 − 5 = 7 cm; sisi hilang menegak = 9 − 4 = 5 cm. Perimeter = 12 + 9 + 5 + 5 + 7 + 4 = 42 cm.' `
    'Missing horizontal = 12 − 5 = 7 cm; missing vertical = 9 − 4 = 5 cm. Perimeter = 12 + 9 + 5 + 5 + 7 + 4 = 42 cm.' `
    'Kaedah 1: Cari Dua Sisi Hilang Dahulu' 'Method 1: Find Both Missing Sides First' @(
        (Make-Step 1 1 'Sisi mendatar hilang = 12 − 5 = 7 cm.' 'Missing horizontal side = 12 − 5 = 7 cm.' $d_q15 $d_q15 '12 − 5 = 7 cm' '12 − 5 = 7 cm' 'Tolak selari' 'Subtract parallel'),
        (Make-Step 1 2 'Sisi menegak hilang = 9 − 4 = 5 cm.' 'Missing vertical side = 9 − 4 = 5 cm.' $d_q15a $d_q15a '9 − 4 = 5 cm' '9 − 4 = 5 cm' 'Lengkap 6 sisi' 'All 6 sides'),
        (Make-Step 1 3 'Jumlah: 12 + 9 + 5 + 5 + 7 + 4 = 42 cm.' 'Total: 12 + 9 + 5 + 5 + 7 + 4 = 42 cm.' $d_q15a $d_q15a 'Jumlah = 42 cm' 'Sum = 42 cm' 'Tambah semua' 'Add all'),
        (Make-Step 1 4 'Perimeter bentuk-L ialah 42 cm.' 'L-shape perimeter is 42 cm.' $d_q15a $d_q15a '✓ 42 cm' '✓ 42 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Tolak Keluar ke Segi Empat Penuh' 'Method 2: Push-Out to Full Rectangle' @(
        (Make-Step 2 1 'Lebar penuh = 12 cm, tinggi penuh = 9 cm.' 'Full width = 12 cm, full height = 9 cm.' $d_q15 $d_q15 'p = 12, t = 9' 'w = 12, h = 9' 'Tolak sudut lekuk' 'Push inner corner'),
        (Make-Step 2 2 'Tambah dimensi penuh: 12 + 9 = 21 cm.' 'Add full dimensions: 12 + 9 = 21 cm.' $d_q15 $d_q15 '12 + 9 = 21' '12 + 9 = 21' 'Separuh lilitan' 'Half perimeter'),
        (Make-Step 2 3 'Darab 2: 2 × 21 = 42 cm.' 'Multiply by 2: 2 × 21 = 42 cm.' $d_q15a $d_q15a '2 × 21 = 42 cm' '2 × 21 = 42 cm' 'Sifat bentuk-L' 'L-shape property'),
        (Make-Step 2 4 'Jawapannya 42 cm.' 'Answer is 42 cm.' $d_q15a $d_q15a '✓ 42 cm' '✓ 42 cm' 'Tepat' 'Exact')
    )))

# 16 (medium, 3)
$d_q16 = '<polygon points="48,54 120,54 158,89 120,124 48,124" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="120" y1="54" x2="120" y2="124" stroke="#f87171" stroke-width="2" stroke-dasharray="4,3"/><text x="84" y="48" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">10 cm</text><text x="42" y="92" text-anchor="end" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">6 cm</text><text x="148" y="68" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">5 cm</text><text x="148" y="114" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">5 cm</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-16' $L3_id $L3_bm $L3_en 'medium' `
    'Segi empat tepat 10 × 6 dicantum segi tiga 5, 5, 6' 'Rectangle 10 × 6 joined with triangle 5, 5, 6' `
    'Sebuah segi empat tepat 10 cm × 6 cm dicantumkan pada sisi 6 cm dengan sebuah segi tiga sama kaki yang mempunyai dua sisi luar 5 cm setiap satu. Hitung perimeter seluruh rajah.' `
    'A 10 cm × 6 cm rectangle is joined along its 6 cm side to an isosceles triangle with two outer sides of 5 cm each. Calculate the perimeter of the whole figure.' `
    @('48 cm','42 cm','32 cm','36 cm') @('48 cm','42 cm','32 cm','36 cm') 3 `
    'Sisi cantuman 6 cm berada di dalam dan tidak dikira. Sisi luar = 10 + 5 + 5 + 10 + 6 = 36 cm.' `
    'The 6 cm joined edge is inside and excluded. Outer sides = 10 + 5 + 5 + 10 + 6 = 36 cm.' `
    'Kaedah 1: Jejak Semua 5 Sisi Luar' 'Method 1: Trace All 5 Outer Sides' @(
        (Make-Step 1 1 'Sisi luar segi empat tepat: 6 + 10 + 10 = 26.' 'Rectangle outer sides: 6 + 10 + 10 = 26.' $d_q16 $d_q16 '6 + 10 + 10 = 26' '6 + 10 + 10 = 26' '3 sisi luar' '3 outer sides'),
        (Make-Step 1 2 'Sisi luar segi tiga: 5 + 5 = 10 cm.' 'Triangle outer sides: 5 + 5 = 10 cm.' $d_q16 $d_q16 '5 + 5 = 10 cm' '5 + 5 = 10 cm' '2 sisi luar' '2 outer sides'),
        (Make-Step 1 3 'Jumlah: 26 + 10 = 36 cm.' 'Total: 26 + 10 = 36 cm.' $d_q16 $d_q16 '26 + 10 = 36 cm' '26 + 10 = 36 cm' 'Abaikan 6 cm dalam' 'Ignore inner 6 cm'),
        (Make-Step 1 4 'Perimeter seluruh rajah ialah 36 cm.' 'Whole figure perimeter is 36 cm.' $d_q16 $d_q16 '✓ 36 cm' '✓ 36 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Tolak 2 × Sisi Cantuman' 'Method 2: Subtract 2 × Joined Edge' @(
        (Make-Step 2 1 'Jumlah perimeter asal: 32 + 16 = 48 cm.' 'Sum of separate perimeters: 32 + 16 = 48 cm.' $d_q16 $d_q16 '32 + 16 = 48' '32 + 16 = 48' '2(10+6) &amp; 5+5+6' '2(10+6) &amp; 5+5+6'),
        (Make-Step 2 2 'Sisi cantuman 6 cm hilang pada kedua-dua bentuk.' '6 cm joined edge disappears from both.' $d_q16 $d_q16 '2 × 6 = 12 cm' '2 × 6 = 12 cm' 'Bahagian dalam' 'Interior part'),
        (Make-Step 2 3 'Tolak 12 cm: 48 − 12 = 36 cm.' 'Subtract 12 cm: 48 − 12 = 36 cm.' $d_q16 $d_q16 '48 − 12 = 36 cm' '48 − 12 = 36 cm' 'Hasil tolak' 'Difference'),
        (Make-Step 2 4 'Jawapannya 36 cm.' 'Answer is 36 cm.' $d_q16 $d_q16 '✓ 36 cm' '✓ 36 cm' 'Tepat' 'Exact')
    )))

# 17 (medium, 0)
$d_q17 = '<polygon points="48,54 156,54 156,78 116,78 116,130 88,130 88,78 48,78" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="48" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">14 cm</text><text x="163" y="70" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">3 cm</text><text x="122" y="108" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">6 cm</text><text x="102" y="142" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">4 cm</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-17' $L3_id $L3_bm $L3_en 'medium' `
    'Bentuk-T simetri: palang 14×3, tiang 4×6' 'Symmetric T-shape: bar 14×3, stem 4×6' `
    'Sebuah bentuk-T simetri mempunyai palang atas berukuran 14 cm lebar dan 3 cm tebal, serta tiang tengah berukuran 4 cm lebar dan 6 cm tinggi di bawah palang. Hitung perimeter bentuk-T itu.' `
    'A symmetric T-shape has a top bar 14 cm wide and 3 cm thick, and a central stem 4 cm wide and 6 cm tall below the bar. Calculate its perimeter.' `
    @('46 cm','40 cm','34 cm','50 cm') @('46 cm','40 cm','34 cm','50 cm') 0 `
    'Lebar mendatar atas = 14 cm; jumlah mendatar bawah = 14 cm. Tinggi penuh = 3 + 6 = 9 cm (kiri & kanan). Perimeter = 14 + 14 + 9 + 9 = 46 cm.' `
    'Top horizontal = 14 cm; bottom horizontal parts sum to 14 cm. Full height = 3 + 6 = 9 cm on left & right. Perimeter = 14 + 14 + 9 + 9 = 46 cm.' `
    'Kaedah 1: Kira Bahu & Semua Sisi' 'Method 1: Find Shoulders & All Sides' @(
        (Make-Step 1 1 'Setiap bahu bawah = (14 − 4) ÷ 2 = 5 cm.' 'Each lower shoulder = (14 − 4) ÷ 2 = 5 cm.' $d_q17 $d_q17 'Bahu = 5 cm' 'Shoulder = 5 cm' 'Simetri' 'Symmetric'),
        (Make-Step 1 2 'Sisi mendatar: 14 + 5 + 4 + 5 = 28 cm.' 'Horizontal sides: 14 + 5 + 4 + 5 = 28 cm.' $d_q17 $d_q17 'Mendatar = 28' 'Horiz = 28' 'Semua mendatar' 'All horizontal'),
        (Make-Step 1 3 'Sisi menegak: 3 + 3 + 6 + 6 = 18 → 28 + 18 = 46.' 'Vertical sides: 3 + 3 + 6 + 6 = 18 → 28 + 18 = 46.' $d_q17 $d_q17 '28 + 18 = 46 cm' '28 + 18 = 46 cm' 'Jumlah akhir' 'Final sum'),
        (Make-Step 1 4 'Perimeter bentuk-T ialah 46 cm.' 'T-shape perimeter is 46 cm.' $d_q17 $d_q17 '✓ 46 cm' '✓ 46 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Kotak Pembungkus Penuh' 'Method 2: Full Bounding Box' @(
        (Make-Step 2 1 'Lebar penuh = 14 cm; tinggi penuh = 3 + 6 = 9 cm.' 'Full width = 14 cm; full height = 3 + 6 = 9 cm.' $d_q17 $d_q17 'p = 14, t = 9' 'w = 14, h = 9' 'Tiada lekuk berbalik' 'No inward pocket'),
        (Make-Step 2 2 'Tambah lebar dan tinggi: 14 + 9 = 23 cm.' 'Add width and height: 14 + 9 = 23 cm.' $d_q17 $d_q17 '14 + 9 = 23' '14 + 9 = 23' 'Separuh lilitan' 'Half perimeter'),
        (Make-Step 2 3 'Darab 2: 2 × 23 = 46 cm.' 'Multiply by 2: 2 × 23 = 46 cm.' $d_q17 $d_q17 '2 × 23 = 46 cm' '2 × 23 = 46 cm' 'Semua sisi luar' 'All outer sides'),
        (Make-Step 2 4 'Jawapannya 46 cm.' 'Answer is 46 cm.' $d_q17 $d_q17 '✓ 46 cm' '✓ 46 cm' 'Tepat' 'Exact')
    )))

# 18 (medium, 1)
$d_q18 = '<rect x="52" y="54" width="34" height="34" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2"/><rect x="86" y="54" width="34" height="34" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2"/><rect x="120" y="54" width="34" height="34" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2"/><rect x="86" y="88" width="34" height="34" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2"/><text x="103" y="48" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">4 petak (4 cm)</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-18' $L3_id $L3_bm $L3_en 'medium' `
    '4 segi empat sama bersisi 4 cm disusun membentuk T' '4 squares of side 4 cm arranged in a T' `
    'Empat buah segi empat sama bersisi 4 cm dicantumkan mengikut susunan bentuk-T (tiga di baris atas, satu di bawah petak tengah). Hitung perimeter rajah gabungan itu.' `
    'Four 4 cm squares are joined to form a T-shape (three across the top row, one below the middle square). Calculate the composite perimeter.' `
    @('64 cm','40 cm','48 cm','36 cm') @('64 cm','40 cm','48 cm','36 cm') 1 `
    'Setiap sisi petak = 4 cm. Bilang sisi luar di sekeliling bentuk-T: 10 segmen luar. Perimeter = 10 × 4 = 40 cm.' `
    'Each square side = 4 cm. Count the outer segments around the T-shape: 10 outer segments. Perimeter = 10 × 4 = 40 cm.' `
    'Kaedah 1: Bilang Segmen Sisi Luar' 'Method 1: Count Outer Side Segments' @(
        (Make-Step 1 1 'Setiap petak ada 4 sisi sepanjang 4 cm.' 'Each square has 4 sides of 4 cm.' $d_q18 $d_q18 '1 segmen = 4 cm' '1 segment = 4 cm' 'Asas grid' 'Grid unit'),
        (Make-Step 1 2 'Bilang sempadan luar: atas 3, bawah 3, tepi 4.' 'Count outer edges: top 3, bottom 3, sides 4.' $d_q18 $d_q18 '3 + 3 + 4 = 10' '3 + 3 + 4 = 10' '10 segmen luar' '10 outer segments'),
        (Make-Step 1 3 'Darab: 10 × 4 = 40 cm.' 'Multiply: 10 × 4 = 40 cm.' $d_q18 $d_q18 '10 × 4 = 40 cm' '10 × 4 = 40 cm' 'Jumlah perimeter' 'Total perimeter'),
        (Make-Step 1 4 'Perimeter rajah ialah 40 cm.' 'Composite perimeter is 40 cm.' $d_q18 $d_q18 '✓ 40 cm' '✓ 40 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Tolak Cantuman Dalaman' 'Method 2: Subtract Internal Joins' @(
        (Make-Step 2 1 '4 petak berasingan = 4 × 16 = 64 cm.' '4 separate squares = 4 × 16 = 64 cm.' $d_q18 $d_q18 '4 × 16 = 64 cm' '4 × 16 = 64 cm' 'Jumlah asal' 'Initial total'),
        (Make-Step 2 2 'Terdapat 3 garis cantuman dalaman (6 sisi).' 'There are 3 internal joins (6 edges).' $d_q18 $d_q18 '6 × 4 = 24 cm' '6 × 4 = 24 cm' 'Sisi tersembunyi' 'Hidden edges'),
        (Make-Step 2 3 'Tolak: 64 − 24 = 40 cm.' 'Subtract: 64 − 24 = 40 cm.' $d_q18 $d_q18 '64 − 24 = 40 cm' '64 − 24 = 40 cm' 'Baki luar' 'Remaining outer'),
        (Make-Step 2 4 'Jawapannya 40 cm.' 'Answer is 40 cm.' $d_q18 $d_q18 '✓ 40 cm' '✓ 40 cm' 'Tepat' 'Exact')
    )))

Write-Output "Part 1 (18 questions) loaded"
