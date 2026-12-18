# 19 (medium, 2)
$d_q19 = '<polygon points="48,54 84,54 84,82 120,82 120,108 156,108 156,130 48,130" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="143" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">15 cm</text><text x="42" y="96" text-anchor="end" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">12 cm</text><text x="102" y="76" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="8.5" font-weight="700" fill="#fde68a">3 anak tangga</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-19' $L3_id $L3_bm $L3_en 'medium' `
    'Bentuk tangga 3 tingkat: tapak 15 cm, tinggi 12 cm' '3-step staircase: base 15 cm, height 12 cm' `
    'Sebuah bentuk tangga menurun mempunyai jumlah tapak 15 cm dan jumlah tinggi kiri 12 cm dengan 3 anak tangga sekata. Hitung perimeternya.' `
    'A descending staircase shape has a total base of 15 cm and total left height of 12 cm with 3 uniform steps. Calculate its perimeter.' `
    @('27 cm','42 cm','54 cm','60 cm') @('27 cm','42 cm','54 cm','60 cm') 2 `
    'Jumlah semua anak tangga mendatar = 15 cm dan jumlah semua anak tangga menegak = 12 cm. Maka perimeter = 2(15 + 12) = 54 cm.' `
    'All horizontal treads sum to 15 cm and all vertical risers sum to 12 cm. So perimeter = 2(15 + 12) = 54 cm.' `
    'Kaedah 1: Kira Saiz Setiap Anak Tangga' 'Method 1: Find Each Step Size' @(
        (Make-Step 1 1 'Setiap mendatar = 15 ÷ 3 = 5; menegak = 12 ÷ 3 = 4.' 'Each tread = 15 ÷ 3 = 5; riser = 12 ÷ 3 = 4.' $d_q19 $d_q19 '5 cm &amp; 4 cm' '5 cm &amp; 4 cm' '3 tangga sama' '3 equal steps'),
        (Make-Step 1 2 'Jumlah semua tangga = 3(5 + 4) = 27 cm.' 'Sum of all steps = 3(5 + 4) = 27 cm.' $d_q19 $d_q19 '3 × 9 = 27 cm' '3 × 9 = 27 cm' 'Sisi bertangga' 'Stepped side'),
        (Make-Step 1 3 'Tambah tapak & kiri: 27 + 15 + 12 = 54 cm.' 'Add base & left: 27 + 15 + 12 = 54 cm.' $d_q19 $d_q19 '27 + 27 = 54 cm' '27 + 27 = 54 cm' 'Jumlah penuh' 'Full total'),
        (Make-Step 1 4 'Perimeter tangga ialah 54 cm.' 'Staircase perimeter is 54 cm.' $d_q19 $d_q19 '✓ 54 cm' '✓ 54 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Tolak Keluar ke Segi Empat' 'Method 2: Push-Out to Rectangle' @(
        (Make-Step 2 1 'Jumlah mendatar atas = tapak = 15 cm.' 'Sum of top treads = base = 15 cm.' $d_q19 $d_q19 'Mendatar = 15+15' 'Horiz = 15+15' 'Selari mendatar' 'Parallel horiz'),
        (Make-Step 2 2 'Jumlah menegak kanan = kiri = 12 cm.' 'Sum of right risers = left = 12 cm.' $d_q19 $d_q19 'Menegak = 12+12' 'Vert = 12+12' 'Selari menegak' 'Parallel vert'),
        (Make-Step 2 3 'Perimeter = 2(15 + 12) = 54 cm.' 'Perimeter = 2(15 + 12) = 54 cm.' $d_q19 $d_q19 '2 × 27 = 54 cm' '2 × 27 = 54 cm' 'Rumus penuh' 'Full formula'),
        (Make-Step 2 4 'Jawapannya 54 cm.' 'Answer is 54 cm.' $d_q19 $d_q19 '✓ 54 cm' '✓ 54 cm' 'Tepat' 'Exact')
    )))

# 20 (hard, 3)
$d_q20 = '<polygon points="46,52 158,52 158,124 128,124 128,84 76,84 76,124 46,124" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="46" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">16 cm</text><text x="40" y="92" text-anchor="end" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">10 cm</text><text x="102" y="78" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="8.5" font-weight="700" fill="#fde68a">lekuk 5 cm</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-20' $L3_id $L3_bm $L3_en 'hard' `
    'Bentuk-U: lebar 16 cm, tinggi 10 cm, lekuk dalam 5 cm' 'U-shape: width 16 cm, height 10 cm, inner notch 5 cm deep' `
    'Sebuah blok berbentuk-U mempunyai lebar luar 16 cm dan tinggi luar 10 cm. Di bahagian tengah bawah terdapat lekuk segi empat tepat sedalam 5 cm. Hitung perimeter blok itu.' `
    'A U-shaped block has outer width 16 cm and outer height 10 cm. At the bottom middle there is a rectangular notch 5 cm deep. Calculate its perimeter.' `
    @('52 cm','57 cm','67 cm','62 cm') @('52 cm','57 cm','67 cm','62 cm') 3 `
    'Bentuk-U mempunyai 2 dinding menegak tambahan di dalam lekuk (5 cm + 5 cm = 10 cm). Perimeter = 2(16 + 10) + 2(5) = 52 + 10 = 62 cm.' `
    'A U-shape adds 2 extra vertical walls inside the notch (5 cm + 5 cm = 10 cm). Perimeter = 2(16 + 10) + 2(5) = 52 + 10 = 62 cm.' `
    'Kaedah 1: Segi Empat Penuh + 2 Dinding Lekuk' 'Method 1: Full Rectangle + 2 Notch Walls' @(
        (Make-Step 1 1 'Perimeter luar penuh = 2(16 + 10) = 52 cm.' 'Full outer rectangle = 2(16 + 10) = 52 cm.' $d_q20 $d_q20 '2(16+10) = 52' '2(16+10) = 52' 'Luar asas' 'Outer base'),
        (Make-Step 1 2 'Lekuk menambah 2 dinding dalam sedalam 5 cm.' 'Notch adds 2 inner walls of depth 5 cm.' $d_q20 $d_q20 '2 × 5 = 10 cm' '2 × 5 = 10 cm' 'Dinding lekuk' 'Notch walls'),
        (Make-Step 1 3 'Jumlah: 52 + 10 = 62 cm.' 'Total: 52 + 10 = 62 cm.' $d_q20 $d_q20 '52 + 10 = 62 cm' '52 + 10 = 62 cm' 'Tambah dinding' 'Add walls'),
        (Make-Step 1 4 'Perimeter blok-U ialah 62 cm.' 'U-block perimeter is 62 cm.' $d_q20 $d_q20 '✓ 62 cm' '✓ 62 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Kumpul Mendatar & Menegak' 'Method 2: Group Horizontal & Vertical' @(
        (Make-Step 2 1 'Jumlah mendatar atas & bawah = 16 + 16 = 32.' 'Top & bottom horizontal = 16 + 16 = 32.' $d_q20 $d_q20 'Mendatar = 32' 'Horiz = 32' 'Atas + bawah' 'Top + bottom'),
        (Make-Step 2 2 'Menegak luar (10+10) + dalam (5+5) = 30.' 'Outer vert (10+10) + inner (5+5) = 30.' $d_q20 $d_q20 'Menegak = 30' 'Vert = 30' '4 dinding' '4 walls'),
        (Make-Step 2 3 '32 + 30 = 62 cm.' '32 + 30 = 62 cm.' $d_q20 $d_q20 '32 + 30 = 62 cm' '32 + 30 = 62 cm' 'Jumlah akhir' 'Final sum'),
        (Make-Step 2 4 'Jawapannya 62 cm.' 'Answer is 62 cm.' $d_q20 $d_q20 '✓ 62 cm' '✓ 62 cm' 'Tepat' 'Exact')
    )))

# 21 (hard, 0)
$d_q21 = '<polygon points="48,124 88,54 128,124" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2"/><polygon points="88,124 128,54 168,124" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2"/><text x="64" y="84" text-anchor="end" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">6 cm</text><text x="108" y="138" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">tindih 2 cm</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-21' $L3_id $L3_bm $L3_en 'hard' `
    '2 segi tiga sama sisi (6 cm) bertindih pada tapak 2 cm' '2 equilateral triangles (6 cm) overlapping 2 cm on base' `
    'Dua segi tiga sama sisi bersisi 6 cm diletakkan sebaris di atas satu garis lurus sehingga bertindih membentuk segi tiga sama sisi kecil bersisi 2 cm di tengah. Hitung perimeter luar bentuk gabungan itu.' `
    'Two equilateral triangles of side 6 cm sit side-by-side on a straight line, overlapping in a small 2 cm equilateral triangle in the middle. Calculate the outer perimeter of the combined shape.' `
    @('30 cm','36 cm','32 cm','28 cm') @('30 cm','36 cm','32 cm','28 cm') 0 `
    'Sisi luar yang hilang akibat pertindihan ialah dua sisi atas segi tiga kecil (2 + 2 = 4 cm) dan tapak tindih 2 cm di bawah (jumlah 6 cm). Perimeter = 36 − 6 = 30 cm.' `
    'The hidden edges from overlapping are the two 2 cm slant sides inside plus the 2 cm overlapping base (total 6 cm). Perimeter = 36 − 6 = 30 cm.' `
    'Kaedah 1: Tolak Bahagian Bertindih' 'Method 1: Subtract Overlapping Edges' @(
        (Make-Step 1 1 '2 segi tiga berasingan: 18 + 18 = 36 cm.' '2 separate triangles: 18 + 18 = 36 cm.' $d_q21 $d_q21 '2 × 18 = 36 cm' '2 × 18 = 36 cm' 'Sebelum tindih' 'Before overlap'),
        (Make-Step 1 2 'Segi tiga tindih bersisi 2 cm ada perimeter 6 cm.' 'Overlap triangle (side 2 cm) has perimeter 6 cm.' $d_q21 $d_q21 'Tindih = 6 cm' 'Overlap = 6 cm' '3 sisi × 2 cm' '3 sides × 2 cm'),
        (Make-Step 1 3 'Tolak 6 cm daripada 36 cm: 36 − 6 = 30 cm.' 'Subtract 6 cm from 36 cm: 36 − 6 = 30 cm.' $d_q21 $d_q21 '36 − 6 = 30 cm' '36 − 6 = 30 cm' 'Buang sisi dalam' 'Remove inner'),
        (Make-Step 1 4 'Perimeter luar ialah 30 cm.' 'Outer perimeter is 30 cm.' $d_q21 $d_q21 '✓ 30 cm' '✓ 30 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Jejak Sempadan Luar' 'Method 2: Trace Outer Boundary' @(
        (Make-Step 2 1 'Tapak bawah = 6 + 6 − 2 = 10 cm.' 'Bottom base = 6 + 6 − 2 = 10 cm.' $d_q21 $d_q21 'Tapak = 10 cm' 'Base = 10 cm' 'Tolak tindih 2' 'Minus 2 overlap'),
        (Make-Step 2 2 'Dua tepi luar = 6 + 6 = 12 cm.' 'Two outer slants = 6 + 6 = 12 cm.' $d_q21 $d_q21 'Tepi = 12 cm' 'Slants = 12 cm' 'Kiri &amp; kanan' 'Left &amp; right'),
        (Make-Step 2 3 'Dua cerun dalam ke lekuk V = 4 + 4 = 8 → 10+12+8.' 'Two inner V-edges = 4 + 4 = 8 → 10+12+8.' $d_q21 $d_q21 '22 + 8 = 30 cm' '22 + 8 = 30 cm' '6 − 2 = 4 setiap satu' '6 − 2 = 4 each'),
        (Make-Step 2 4 'Jawapannya 30 cm.' 'Answer is 30 cm.' $d_q21 $d_q21 '✓ 30 cm' '✓ 30 cm' 'Tepat' 'Exact')
    )))

# Ladder 4: sisi-hilang-algebra-perimeter (22..28)
$L4_id = 'sisi-hilang-algebra-perimeter'
$L4_bm = 'Tangga 4: Sisi Hilang & Algebra Perimeter'
$L4_en = 'Step 4: Missing Sides & Perimeter Algebra'

# 22 (easy, 1)
$d_q22 = Svg-Rect '13 cm' '?'
[void]$qs.Add((Make-Q 'sm-f1-p10a-22' $L4_id $L4_bm $L4_en 'easy' `
    'Segi empat tepat: P = 42 cm, panjang = 13 cm' 'Rectangle: P = 42 cm, length = 13 cm' `
    'Perimeter sebuah segi empat tepat ialah 42 cm. Jika panjangnya 13 cm, berapakah lebarnya?' `
    'The perimeter of a rectangle is 42 cm. If its length is 13 cm, what is its width?' `
    @('16 cm','8 cm','29 cm','21 cm') @('16 cm','8 cm','29 cm','21 cm') 1 `
    'Separuh perimeter = 42 ÷ 2 = 21 cm. Lebar = 21 − 13 = 8 cm.' `
    'Half perimeter = 42 ÷ 2 = 21 cm. Width = 21 − 13 = 8 cm.' `
    'Kaedah 1: Bahagi 2 Dahulu (P ÷ 2)' 'Method 1: Divide by 2 First (P ÷ 2)' @(
        (Make-Step 1 1 'P ÷ 2 memberi (panjang + lebar): 42 ÷ 2.' 'P ÷ 2 gives (length + width): 42 ÷ 2.' $d_q22 $d_q22 '42 ÷ 2 = 21 cm' '42 ÷ 2 = 21 cm' 'Separuh lilitan' 'Half perimeter'),
        (Make-Step 1 2 'Tolak panjang 13 cm daripada 21 cm.' 'Subtract length 13 cm from 21 cm.' $d_q22 $d_q22 '21 − 13' '21 − 13' 'Cari lebar' 'Find width'),
        (Make-Step 1 3 '21 − 13 = 8 cm.' '21 − 13 = 8 cm.' $d_q22 $d_q22 'l = 8 cm' 'w = 8 cm' 'Hasil tolak' 'Difference'),
        (Make-Step 1 4 'Lebar segi empat tepat ialah 8 cm.' 'Rectangle width is 8 cm.' $d_q22 $d_q22 '✓ 8 cm' '✓ 8 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Tolak Dua Panjang, Bahagi 2' 'Method 2: Subtract 2 Lengths, Divide by 2' @(
        (Make-Step 2 1 'Dua panjang = 13 + 13 = 26 cm.' 'Two lengths = 13 + 13 = 26 cm.' $d_q22 $d_q22 '2 × 13 = 26 cm' '2 × 13 = 26 cm' 'Atas &amp; bawah' 'Top &amp; bottom'),
        (Make-Step 2 2 'Baki untuk dua lebar = 42 − 26 = 16 cm.' 'Remaining for 2 widths = 42 − 26 = 16 cm.' $d_q22 $d_q22 '42 − 26 = 16 cm' '42 − 26 = 16 cm' 'Dua lebar' 'Two widths'),
        (Make-Step 2 3 'Bahagi 2: 16 ÷ 2 = 8 cm.' 'Divide by 2: 16 ÷ 2 = 8 cm.' $d_q22 $d_q22 '16 ÷ 2 = 8 cm' '16 ÷ 2 = 8 cm' 'Satu lebar' 'One width'),
        (Make-Step 2 4 'Jawapannya 8 cm.' 'Answer is 8 cm.' $d_q22 $d_q22 '✓ 8 cm' '✓ 8 cm' 'Tepat' 'Exact')
    )))

# 23 (easy, 2)
$d_q23 = Svg-Tri '?' '?' '10 cm' $true
[void]$qs.Add((Make-Q 'sm-f1-p10a-23' $L4_id $L4_bm $L4_en 'easy' `
    'Segi tiga sama kaki: P = 34 cm, tapak = 10 cm' 'Isosceles triangle: P = 34 cm, base = 10 cm' `
    'Sebuah segi tiga sama kaki mempunyai perimeter 34 cm dan panjang tapak 10 cm. Hitung panjang setiap sisi yang sama.' `
    'An isosceles triangle has a perimeter of 34 cm and a base of 10 cm. Calculate the length of each equal side.' `
    @('24 cm','17 cm','12 cm','14 cm') @('24 cm','17 cm','12 cm','14 cm') 2 `
    'Tolak tapak: 34 − 10 = 24 cm. Bahagi 2 untuk setiap sisi sama: 24 ÷ 2 = 12 cm.' `
    'Subtract base: 34 − 10 = 24 cm. Divide by 2 for each equal side: 24 ÷ 2 = 12 cm.' `
    'Kaedah 1: Tolak Tapak & Bahagi 2' 'Method 1: Subtract Base & Divide by 2' @(
        (Make-Step 1 1 'Tolak tapak 10 cm daripada 34 cm.' 'Subtract 10 cm base from 34 cm.' $d_q23 $d_q23 '34 − 10 = 24 cm' '34 − 10 = 24 cm' 'Jumlah 2 kaki' 'Sum of 2 legs'),
        (Make-Step 1 2 'Kedua-dua sisi sama panjang, bahagi 2.' 'Both legs are equal, divide by 2.' $d_q23 $d_q23 '24 ÷ 2' '24 ÷ 2' 'Setiap kaki' 'Each leg'),
        (Make-Step 1 3 '24 ÷ 2 = 12 cm.' '24 ÷ 2 = 12 cm.' $d_q23 $d_q23 '12 cm' '12 cm' 'Hasil bahagi' 'Quotient'),
        (Make-Step 1 4 'Setiap sisi sama ialah 12 cm.' 'Each equal side is 12 cm.' $d_q23 $d_q23 '✓ 12 cm' '✓ 12 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Persamaan Linear 2s + 10 = 34' 'Method 2: Linear Equation 2s + 10 = 34' @(
        (Make-Step 2 1 'Bentuk persamaan: 2s + 10 = 34.' 'Form equation: 2s + 10 = 34.' $d_q23 $d_q23 '2s + 10 = 34' '2s + 10 = 34' 's = sisi sama' 's = equal side'),
        (Make-Step 2 2 'Tolak 10 kedua-dua belah: 2s = 24.' 'Subtract 10 from both sides: 2s = 24.' $d_q23 $d_q23 '2s = 24' '2s = 24' 'Asingkan 2s' 'Isolate 2s'),
        (Make-Step 2 3 'Bahagi 2: s = 12 cm.' 'Divide by 2: s = 12 cm.' $d_q23 $d_q23 's = 12 cm' 's = 12 cm' 'Nilai s' 'Value of s'),
        (Make-Step 2 4 'Jawapannya 12 cm.' 'Answer is 12 cm.' $d_q23 $d_q23 '✓ 12 cm' '✓ 12 cm' 'Tepat' 'Exact')
    )))

# 24 (medium, 3)
$d_q24 = Svg-RegPoly 'P = 60 cm' 's = ?'
[void]$qs.Add((Make-Q 'sm-f1-p10a-24' $L4_id $L4_bm $L4_en 'medium' `
    'Pentagon sekata & segi empat sama berperimeter sama' 'Regular pentagon & square with equal perimeter' `
    'Sebatang dawai dibengkokkan menjadi sebuah segi empat sama bersisi 15 cm. Dawai yang sama diluruskan semula dan dibentuk menjadi sebuah pentagon sekata. Hitung panjang sisi pentagon itu.' `
    'A wire is bent into a square of side 15 cm. The same wire is straightened and reshaped into a regular pentagon. Calculate the side length of the pentagon.' `
    @('15 cm','10 cm','20 cm','12 cm') @('15 cm','10 cm','20 cm','12 cm') 3 `
    'Panjang dawai = perimeter segi empat sama = 4 × 15 = 60 cm. Sisi pentagon (5 sisi) = 60 ÷ 5 = 12 cm.' `
    'Wire length = square perimeter = 4 × 15 = 60 cm. Pentagon side (5 sides) = 60 ÷ 5 = 12 cm.' `
    'Kaedah 1: Cari Panjang Dawai, Bahagi 5' 'Method 1: Find Wire Length, Divide by 5' @(
        (Make-Step 1 1 'Panjang dawai = 4 × 15 = 60 cm.' 'Wire length = 4 × 15 = 60 cm.' $d_q24 $d_q24 'P = 4 × 15 = 60' 'P = 4 × 15 = 60' 'Perimeter sama' 'Same perimeter'),
        (Make-Step 1 2 'Pentagon sekata ada 5 sisi sama panjang.' 'Regular pentagon has 5 equal sides.' $d_q24 $d_q24 '60 ÷ 5' '60 ÷ 5' 'Bahagi 5 sisi' 'Divide by 5'),
        (Make-Step 1 3 '60 ÷ 5 = 12 cm.' '60 ÷ 5 = 12 cm.' $d_q24 $d_q24 's = 12 cm' 's = 12 cm' 'Hasil bahagi' 'Quotient'),
        (Make-Step 1 4 'Panjang sisi pentagon ialah 12 cm.' 'Pentagon side length is 12 cm.' $d_q24 $d_q24 '✓ 12 cm' '✓ 12 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Persamaan 5s = 4 × 15' 'Method 2: Equation 5s = 4 × 15' @(
        (Make-Step 2 1 'Samakan perimeter: 5s = 4 × 15.' 'Equate perimeters: 5s = 4 × 15.' $d_q24 $d_q24 '5s = 60' '5s = 60' 'Dawai kekal' 'Wire conserved'),
        (Make-Step 2 2 'Permudah: s = 4 × (15 ÷ 5) = 4 × 3.' 'Simplify: s = 4 × (15 ÷ 5) = 4 × 3.' $d_q24 $d_q24 's = 4 × 3' 's = 4 × 3' 'Permudah dulu' 'Simplify first'),
        (Make-Step 2 3 '4 × 3 = 12 cm.' '4 × 3 = 12 cm.' $d_q24 $d_q24 's = 12 cm' 's = 12 cm' 'Nilai s' 'Value of s'),
        (Make-Step 2 4 'Jawapannya 12 cm.' 'Answer is 12 cm.' $d_q24 $d_q24 '✓ 12 cm' '✓ 12 cm' 'Tepat' 'Exact')
    )))

# 25 (medium, 0)
$d_q25 = Svg-Rect 'x + 4' 'x'
[void]$qs.Add((Make-Q 'sm-f1-p10a-25' $L4_id $L4_bm $L4_en 'medium' `
    'Segi empat tepat: panjang (x + 4), lebar x, P = 36 cm' 'Rectangle: length (x + 4), width x, P = 36 cm' `
    'Sebuah segi empat tepat mempunyai panjang (x + 4) cm dan lebar x cm. Jika perimeternya ialah 36 cm, cari nilai x.' `
    'A rectangle has length (x + 4) cm and width x cm. If its perimeter is 36 cm, find the value of x.' `
    @('7','8','9','11') @('7','8','9','11') 0 `
    '2(x + 4) + 2x = 36 → 4x + 8 = 36 → 4x = 28 → x = 7.' `
    '2(x + 4) + 2x = 36 → 4x + 8 = 36 → 4x = 28 → x = 7.' `
    'Kaedah 1: Persamaan Penuh 4 Sisi' 'Method 1: Full 4-Side Equation' @(
        (Make-Step 1 1 'Bentuk persamaan: 2(x + 4) + 2x = 36.' 'Form equation: 2(x + 4) + 2x = 36.' $d_q25 $d_q25 '4x + 8 = 36' '4x + 8 = 36' 'Kumpul sebutan' 'Collect terms'),
        (Make-Step 1 2 'Tolak 8: 4x = 36 − 8 = 28.' 'Subtract 8: 4x = 36 − 8 = 28.' $d_q25 $d_q25 '4x = 28' '4x = 28' 'Asingkan 4x' 'Isolate 4x'),
        (Make-Step 1 3 'Bahagi 4: x = 28 ÷ 4 = 7.' 'Divide by 4: x = 28 ÷ 4 = 7.' $d_q25 $d_q25 'x = 7' 'x = 7' 'Nilai x' 'Value of x'),
        (Make-Step 1 4 'Nilai x ialah 7.' 'Value of x is 7.' $d_q25 $d_q25 '✓ x = 7' '✓ x = 7' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Separuh Perimeter (P ÷ 2)' 'Method 2: Half Perimeter (P ÷ 2)' @(
        (Make-Step 2 1 'p + l = 36 ÷ 2 = 18 cm.' 'l + w = 36 ÷ 2 = 18 cm.' $d_q25 $d_q25 '2x + 4 = 18' '2x + 4 = 18' 'Separuh lilitan' 'Half perimeter'),
        (Make-Step 2 2 'Tolak 4: 2x = 18 − 4 = 14.' 'Subtract 4: 2x = 18 − 4 = 14.' $d_q25 $d_q25 '2x = 14' '2x = 14' 'Asingkan 2x' 'Isolate 2x'),
        (Make-Step 2 3 'Bahagi 2: x = 14 ÷ 2 = 7.' 'Divide by 2: x = 14 ÷ 2 = 7.' $d_q25 $d_q25 'x = 7' 'x = 7' 'Nilai x' 'Value of x'),
        (Make-Step 2 4 'Jawapannya 7.' 'Answer is 7.' $d_q25 $d_q25 '✓ 7' '✓ 7' 'Tepat' 'Exact')
    )))

# 26 (medium, 1)
$d_q26 = Svg-Tri '2x' '2x + 1' 'x + 3'
[void]$qs.Add((Make-Q 'sm-f1-p10a-26' $L4_id $L4_bm $L4_en 'medium' `
    'Segi tiga: sisi 2x, 2x + 1, x + 3; P = 29 cm' 'Triangle: sides 2x, 2x + 1, x + 3; P = 29 cm' `
    'Panjang sisi sebuah segi tiga ialah 2x cm, (2x + 1) cm, dan (x + 3) cm. Jika perimeternya ialah 29 cm, hitung panjang sisi yang terpanjang.' `
    'The side lengths of a triangle are 2x cm, (2x + 1) cm, and (x + 3) cm. If its perimeter is 29 cm, calculate the length of the longest side.' `
    @('5 cm','11 cm','10 cm','8 cm') @('5 cm','11 cm','10 cm','8 cm') 1 `
    '2x + (2x + 1) + (x + 3) = 29 → 5x + 4 = 29 → 5x = 25 → x = 5. Tiga sisi ialah 10 cm, 11 cm, 8 cm. Sisi terpanjang = 11 cm.' `
    '2x + (2x + 1) + (x + 3) = 29 → 5x + 4 = 29 → 5x = 25 → x = 5. The sides are 10 cm, 11 cm, 8 cm. Longest side = 11 cm.' `
    'Kaedah 1: Selesaikan x, Ganti Semua Sisi' 'Method 1: Solve x, Substitute All Sides' @(
        (Make-Step 1 1 'Tambah semua sisi: 5x + 4 = 29.' 'Sum all sides: 5x + 4 = 29.' $d_q26 $d_q26 '5x + 4 = 29' '5x + 4 = 29' 'Kumpul sebutan' 'Collect terms'),
        (Make-Step 1 2 '5x = 25 → x = 5.' '5x = 25 → x = 5.' $d_q26 $d_q26 'x = 5' 'x = 5' 'Cari x dahulu' 'Find x first'),
        (Make-Step 1 3 'Sisi: 2(5)=10, 2(5)+1=11, 5+3=8.' 'Sides: 2(5)=10, 2(5)+1=11, 5+3=8.' $d_q26 $d_q26 '10, 11, 8 cm' '10, 11, 8 cm' 'Banding sisi' 'Compare sides'),
        (Make-Step 1 4 'Sisi terpanjang ialah 11 cm.' 'Longest side is 11 cm.' $d_q26 $d_q26 '✓ 11 cm' '✓ 11 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Banding Ungkapan Terbesar' 'Method 2: Compare Largest Expression' @(
        (Make-Step 2 1 '5x = 29 − 4 = 25 → x = 5.' '5x = 29 − 4 = 25 → x = 5.' $d_q26 $d_q26 'x = 5' 'x = 5' 'Selesai persamaan' 'Solve equation'),
        (Make-Step 2 2 'Untuk x = 5, 2x + 1 > 2x > x + 3.' 'For x = 5, 2x + 1 > 2x > x + 3.' $d_q26 $d_q26 'Terpanjang: 2x+1' 'Longest: 2x+1' 'Pilih terbesar' 'Pick largest'),
        (Make-Step 2 3 'Ganti x = 5: 2(5) + 1 = 11 cm.' 'Sub x = 5: 2(5) + 1 = 11 cm.' $d_q26 $d_q26 '10 + 1 = 11 cm' '10 + 1 = 11 cm' 'Hitung nilai' 'Compute value'),
        (Make-Step 2 4 'Jawapannya 11 cm.' 'Answer is 11 cm.' $d_q26 $d_q26 '✓ 11 cm' '✓ 11 cm' 'Tepat' 'Exact')
    )))

# 27 (hard, 2)
$d_q27 = Svg-Rect '2w' 'w'
[void]$qs.Add((Make-Q 'sm-f1-p10a-27' $L4_id $L4_bm $L4_en 'hard' `
    'Segi empat tepat: panjang 2× lebar, P = 4.5 m' 'Rectangle: length 2× width, P = 4.5 m' `
    'Panjang sebuah dewan segi empat tepat ialah dua kali lebarnya. Jika perimeter dewan itu ialah 4.5 m, cari panjangnya dalam cm.' `
    'The length of a rectangular hall is twice its width. If its perimeter is 4.5 m, find its length in cm.' `
    @('75 cm','225 cm','150 cm','300 cm') @('75 cm','225 cm','150 cm','300 cm') 2 `
    '4.5 m = 450 cm. Biar lebar = w, panjang = 2w. P = 2(2w + w) = 6w = 450 → w = 75 cm. Panjang = 2 × 75 = 150 cm.' `
    '4.5 m = 450 cm. Let width = w, length = 2w. P = 2(2w + w) = 6w = 450 → w = 75 cm. Length = 2 × 75 = 150 cm.' `
    'Kaedah 1: Tukar ke cm & Persamaan' 'Method 1: Convert to cm & Equation' @(
        (Make-Step 1 1 '4.5 m = 450 cm; p = 2w.' '4.5 m = 450 cm; l = 2w.' $d_q27 $d_q27 '6w = 450 cm' '6w = 450 cm' '2(2w+w) = 6w' '2(2w+w) = 6w'),
        (Make-Step 1 2 'Lebar w = 450 ÷ 6 = 75 cm.' 'Width w = 450 ÷ 6 = 75 cm.' $d_q27 $d_q27 'w = 75 cm' 'w = 75 cm' 'Cari lebar' 'Find width'),
        (Make-Step 1 3 'Panjang = 2 × 75 = 150 cm.' 'Length = 2 × 75 = 150 cm.' $d_q27 $d_q27 'p = 150 cm' 'l = 150 cm' 'Darab 2' 'Multiply by 2'),
        (Make-Step 1 4 'Panjang dewan ialah 150 cm.' 'Hall length is 150 cm.' $d_q27 $d_q27 '✓ 150 cm' '✓ 150 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Separuh Perimeter & Nisbah' 'Method 2: Half Perimeter & Ratio' @(
        (Make-Step 2 1 'p + w = 4.5 ÷ 2 = 2.25 m = 225 cm.' 'l + w = 4.5 ÷ 2 = 2.25 m = 225 cm.' $d_q27 $d_q27 'p + w = 225 cm' 'l + w = 225 cm' 'Separuh lilitan' 'Half perimeter'),
        (Make-Step 2 2 'Nisbah p : w = 2 : 1 (jumlah 3 bahagian).' 'Ratio l : w = 2 : 1 (total 3 parts).' $d_q27 $d_q27 '1 bhg = 225 ÷ 3' '1 part = 225 ÷ 3' 'Bahagi 3' 'Divide by 3'),
        (Make-Step 2 3 '1 bhg = 75 cm → p (2 bhg) = 150 cm.' '1 part = 75 cm → l (2 parts) = 150 cm.' $d_q27 $d_q27 '2 × 75 = 150 cm' '2 × 75 = 150 cm' '2 bahagian' '2 parts'),
        (Make-Step 2 4 'Jawapannya 150 cm.' 'Answer is 150 cm.' $d_q27 $d_q27 '✓ 150 cm' '✓ 150 cm' 'Tepat' 'Exact')
    )))

# 28 (hard, 3)
$d_q28 = Svg-LShape '14 cm' '10 cm' '?' '4 cm' '6 cm' '?'
[void]$qs.Add((Make-Q 'sm-f1-p10a-28' $L4_id $L4_bm $L4_en 'hard' `
    'Poligon berbucu tegak dengan lekuk x: P = 56 cm' 'Right-angled polygon with notch x: P = 56 cm' `
    'Sebuah poligon berbucu tegak mempunyai lebar luar 14 cm, tinggi kiri 10 cm, dan satu lekuk atas sedalam x cm ke bawah yang menambah dua dinding menegak x cm setiap satu. Jika perimeternya ialah 56 cm, cari x.' `
    'A right-angled polygon has outer width 14 cm, left height 10 cm, and a top notch of depth x cm adding two vertical walls of x cm each. If its perimeter is 56 cm, find x.' `
    @('8 cm','6 cm','2 cm','4 cm') @('8 cm','6 cm','2 cm','4 cm') 3 `
    'Perimeter asas tanpa lekuk = 2(14 + 10) = 48 cm. Lekuk menambah 2x: 48 + 2x = 56 → 2x = 8 → x = 4 cm.' `
    'Base perimeter without notch = 2(14 + 10) = 48 cm. The notch adds 2x: 48 + 2x = 56 → 2x = 8 → x = 4 cm.' `
    'Kaedah 1: Banding dengan Segi Empat Penuh' 'Method 1: Compare to Full Rectangle' @(
        (Make-Step 1 1 'Segi empat penuh = 2(14 + 10) = 48 cm.' 'Full rectangle = 2(14 + 10) = 48 cm.' $d_q28 $d_q28 'Asas = 48 cm' 'Base = 48 cm' 'Tanpa lekuk' 'Without notch'),
        (Make-Step 1 2 'Beza perimeter = 56 − 48 = 8 cm.' 'Perimeter difference = 56 − 48 = 8 cm.' $d_q28 $d_q28 '2x = 56 − 48 = 8' '2x = 56 − 48 = 8' '2 dinding lekuk' '2 notch walls'),
        (Make-Step 1 3 'Bahagi 2: x = 8 ÷ 2 = 4 cm.' 'Divide by 2: x = 8 ÷ 2 = 4 cm.' $d_q28 $d_q28 'x = 4 cm' 'x = 4 cm' 'Kedalaman x' 'Depth x'),
        (Make-Step 1 4 'Nilai x ialah 4 cm.' 'Value of x is 4 cm.' $d_q28 $d_q28 '✓ 4 cm' '✓ 4 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Persamaan Semua Sisi' 'Method 2: Equation of All Sides' @(
        (Make-Step 2 1 'Mendatar = 14 + 14 = 28 cm.' 'Horizontal = 14 + 14 = 28 cm.' $d_q28 $d_q28 '28 + 20 + 2x = 56' '28 + 20 + 2x = 56' 'Menegak = 20+2x' 'Vertical = 20+2x'),
        (Make-Step 2 2 '48 + 2x = 56 → 2x = 8.' '48 + 2x = 56 → 2x = 8.' $d_q28 $d_q28 '2x = 8' '2x = 8' 'Tolak 48' 'Subtract 48'),
        (Make-Step 2 3 'x = 8 ÷ 2 = 4 cm.' 'x = 8 ÷ 2 = 4 cm.' $d_q28 $d_q28 'x = 4 cm' 'x = 4 cm' 'Bahagi 2' 'Divide by 2'),
        (Make-Step 2 4 'Jawapannya 4 cm.' 'Answer is 4 cm.' $d_q28 $d_q28 '✓ 4 cm' '✓ 4 cm' 'Tepat' 'Exact')
    )))

# Ladder 5: anggaran-aplikasi-kbat-10a (29..36)
$L5_id = 'anggaran-aplikasi-kbat-10a'
$L5_bm = 'Tangga 5: Anggaran Perimeter & Aplikasi KBAT'
$L5_en = 'Step 5: Perimeter Estimation & HOTS Applications'

# 29 (easy, 0)
$d_q29 = '<path d="M52 54 V126 M77 54 V126 M102 54 V126 M127 54 V126 M152 54 V126 M42 64 H162 M42 89 H162 M42 114 H162" stroke="#334155" stroke-width="1"/><polygon points="52,64 127,64 127,89 152,89 152,114 52,114" fill="#1d4ed8" fill-opacity="0.3" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="142" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">Grid 1 cm</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-29' $L5_id $L5_bm $L5_en 'easy' `
    'Bentuk pada grid 1 cm × 1 cm (lebar 4, tinggi 2)' 'Shape on 1 cm × 1 cm grid (width 4, height 2)' `
    'Suatu bentuk bertangga dilukis pada grid 1 cm × 1 cm dengan tapak bawah sepanjang 4 petak dan tinggi kiri 2 petak. Berapakah perimeternya?' `
    'A stepped shape is drawn on a 1 cm × 1 cm grid with a bottom base of 4 squares and left height of 2 squares. What is its perimeter?' `
    @('12 cm','8 cm','10 cm','14 cm') @('12 cm','8 cm','10 cm','14 cm') 0 `
    'Lebar penuh = 4 cm, tinggi penuh = 2 cm. Mengikut sempadan grid: 4 + 2 + 3 + 1 + 1 + 1 = 12 cm.' `
    'Full width = 4 cm, full height = 2 cm. Tracing grid edges: 4 + 2 + 3 + 1 + 1 + 1 = 12 cm.' `
    'Kaedah 1: Bilang Segmen Grid Luar' 'Method 1: Count Outer Grid Segments' @(
        (Make-Step 1 1 'Tapak = 4 petak (4 cm), kiri = 2 petak (2 cm).' 'Base = 4 units (4 cm), left = 2 units (2 cm).' $d_q29 $d_q29 '4 + 2 = 6 cm' '4 + 2 = 6 cm' '2 sisi penuh' '2 full sides'),
        (Make-Step 1 2 'Tangga atas = 3 + 1 + 1 + 1 = 6 segmen.' 'Top steps = 3 + 1 + 1 + 1 = 6 segments.' $d_q29 $d_q29 'Tangga = 6 cm' 'Steps = 6 cm' 'Baki sisi' 'Other sides'),
        (Make-Step 1 3 'Jumlah: 6 + 6 = 12 cm.' 'Total: 6 + 6 = 12 cm.' $d_q29 $d_q29 '6 + 6 = 12 cm' '6 + 6 = 12 cm' 'Jumlah segmen' 'Total segments'),
        (Make-Step 1 4 'Perimeter pada grid ialah 12 cm.' 'Grid perimeter is 12 cm.' $d_q29 $d_q29 '✓ 12 cm' '✓ 12 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Rumus Kotak Grid 2(p + t)' 'Method 2: Grid Box 2(w + h)' @(
        (Make-Step 2 1 'Lebar = 4 unit, tinggi = 2 unit.' 'Width = 4 units, height = 2 units.' $d_q29 $d_q29 'p = 4, t = 2' 'w = 4, h = 2' 'Dimensi penuh' 'Full dimensions'),
        (Make-Step 2 2 '4 + 2 = 6 cm.' '4 + 2 = 6 cm.' $d_q29 $d_q29 '4 + 2 = 6' '4 + 2 = 6' 'Separuh' 'Half'),
        (Make-Step 2 3 '2 × 6 = 12 cm.' '2 × 6 = 12 cm.' $d_q29 $d_q29 '2 × 6 = 12 cm' '2 × 6 = 12 cm' 'Darab 2' 'Multiply by 2'),
        (Make-Step 2 4 'Jawapannya 12 cm.' 'Answer is 12 cm.' $d_q29 $d_q29 '✓ 12 cm' '✓ 12 cm' 'Tepat' 'Exact')
    )))

# 30 (easy, 1)
$d_q30 = '<path d="M52 54 V126 M77 54 V126 M102 54 V126 M127 54 V126 M152 54 V126 M42 64 H162 M42 89 H162 M42 114 H162" stroke="#334155" stroke-width="1"/><ellipse cx="102" cy="89" rx="38" ry="20" fill="#1d4ed8" fill-opacity="0.3" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="142" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">Grid 1 cm</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-30' $L5_id $L5_bm $L5_en 'easy' `
    'Anggaran perimeter bentuk melengkung dengan benang' 'Estimating curved perimeter with thread' `
    'Alat apakah yang paling sesuai digunakan bersama pembaris untuk menganggarkan perimeter sehelai daun melengkung yang ditekap di atas kertas?' `
    'Which tool is best used together with a ruler to estimate the perimeter of a curved leaf traced onto paper?' `
    @('Jangka sudut','Seutas benang atau tali','Set sesiku','Jangka lukis') @('Protractor','A piece of thread or string','Set square','Pair of compasses') 1 `
    'Benang atau tali boleh dilentur mengikut sempadan lengkung daun, kemudian diluruskan di atas pembaris untuk mengukur panjangnya.' `
    'A thread or string can curve along the leaf boundary, then be straightened against a ruler to measure its length.' `
    'Kaedah 1: Sifat Sempadan Melengkung' 'Method 1: Curved Boundary Property' @(
        (Make-Step 1 1 'Sempadan daun berbentuk melengkung, bukan lurus.' 'Leaf boundary is curved, not straight.' $d_q30 $d_q30 'Sisi melengkung' 'Curved edge' 'Pembaris kaku' 'Ruler is rigid'),
        (Make-Step 1 2 'Benang boleh dilentur mengikut bentuk lengkung.' 'Thread bends smoothly along curves.' $d_q30 $d_q30 'Lilit benang' 'Trace with thread' 'Ikut sempadan' 'Follow edge'),
        (Make-Step 1 3 'Luruskan benang di tepi pembaris untuk bacaan cm.' 'Straighten thread on ruler to read cm.' $d_q30 $d_q30 'Ukur benang' 'Measure thread' 'Anggaran tepat' 'Good estimate'),
        (Make-Step 1 4 'Jawapannya seutas benang atau tali.' 'Answer is a piece of thread or string.' $d_q30 $d_q30 '✓ Benang / tali' '✓ Thread / string' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Banding Fungsi Alat Geometri' 'Method 2: Compare Geometry Tools' @(
        (Make-Step 2 1 'Jangka sudut & sesiku untuk sudut, bukan lengkung.' 'Protractor & set square measure angles.' $d_q30 $d_q30 'Sudut ✗' 'Angles ✗' 'Bukan panjang' 'Not length'),
        (Make-Step 2 2 'Jangka lukis untuk bulatan tepat sahaja.' 'Compasses draw exact circles only.' $d_q30 $d_q30 'Bulatan ✗' 'Circles ✗' 'Daun tak sekata' 'Irregular leaf'),
        (Make-Step 2 3 'Benang lentur sesuai untuk sempadan tak sekata.' 'Flexible thread fits irregular curves.' $d_q30 $d_q30 'Benang ✓' 'Thread ✓' 'Alat sesuai' 'Right tool'),
        (Make-Step 2 4 'Pilih seutas benang atau tali.' 'Select a piece of thread or string.' $d_q30 $d_q30 '✓ Benang / tali' '✓ Thread / string' 'Tepat' 'Exact')
    )))

# 31 (medium, 2)
$d_q31 = '<rect x="46" y="54" width="112" height="72" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="88" y1="126" x2="116" y2="126" stroke="#0f172a" stroke-width="4"/><text x="102" y="48" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">15 m</text><text x="164" y="94" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">10 m</text><text x="102" y="139" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="8.5" font-weight="700" fill="#fca5a5">pintu 3 m</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-31' $L5_id $L5_bm $L5_en 'medium' `
    'Kebun 15 m × 10 m dengan pintu pagar 3 m' 'Garden 15 m × 10 m with 3 m gate' `
    'Pak Ali hendak memagar sekeliling kebunnya yang berukuran 15 m × 10 m dengan meninggalkan ruang pintu pagar selebar 3 m. Berapakah panjang pagar yang diperlukan?' `
    'Pak Ali wants to fence around his 15 m × 10 m garden, leaving a 3 m opening for a gate. How much fencing is needed?' `
    @('50 m','53 m','47 m','22 m') @('50 m','53 m','47 m','22 m') 2 `
    'Perimeter penuh = 2(15 + 10) = 50 m. Tolak pintu pagar 3 m: 50 − 3 = 47 m.' `
    'Full perimeter = 2(15 + 10) = 50 m. Subtract the 3 m gate: 50 − 3 = 47 m.' `
    'Kaedah 1: Perimeter Penuh − Pintu Pagar' 'Method 1: Full Perimeter − Gate' @(
        (Make-Step 1 1 'Kira perimeter penuh: 2(15 + 10).' 'Find full perimeter: 2(15 + 10).' $d_q31 $d_q31 '2 × 25 = 50 m' '2 × 25 = 50 m' 'Sekeliling kebun' 'Around garden'),
        (Make-Step 1 2 'Pintu pagar 3 m tidak dipasang pagar.' 'The 3 m gate is not fenced.' $d_q31 $d_q31 '50 − 3' '50 − 3' 'Tolak ruang pintu' 'Subtract gate'),
        (Make-Step 1 3 '50 − 3 = 47 m.' '50 − 3 = 47 m.' $d_q31 $d_q31 '47 m' '47 m' 'Panjang pagar' 'Fence length'),
        (Make-Step 1 4 'Panjang pagar diperlukan ialah 47 m.' 'Fencing needed is 47 m.' $d_q31 $d_q31 '✓ 47 m' '✓ 47 m' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Tambah Sisi Berpagar Terus' 'Method 2: Add Fenced Sides Directly' @(
        (Make-Step 2 1 'Tiga sisi penuh = 15 + 10 + 10 = 35.' 'Three full sides = 15 + 10 + 10 = 35.' $d_q31 $d_q31 '15 + 20 = 35 m' '15 + 20 = 35 m' '3 sisi penuh' '3 full sides'),
        (Make-Step 2 2 'Sisi berpintu = 15 − 3 = 12 m.' 'Side with gate = 15 − 3 = 12 m.' $d_q31 $d_q31 '15 − 3 = 12 m' '15 − 3 = 12 m' 'Baki sisi ke-4' '4th side part'),
        (Make-Step 2 3 'Jumlah: 35 + 12 = 47 m.' 'Total: 35 + 12 = 47 m.' $d_q31 $d_q31 '35 + 12 = 47 m' '35 + 12 = 47 m' 'Jumlah pagar' 'Total fence'),
        (Make-Step 2 4 'Jawapannya 47 m.' 'Answer is 47 m.' $d_q31 $d_q31 '✓ 47 m' '✓ 47 m' 'Tepat' 'Exact')
    )))

# 32 (medium, 3)
$d_q32 = Svg-Rect '120 m' '80 m'
[void]$qs.Add((Make-Q 'sm-f1-p10a-32' $L5_id $L5_bm $L5_en 'medium' `
    'Balapan 120 m × 80 m; 5 pusingan' 'Track 120 m × 80 m; 5 rounds' `
    'Aina berjoging mengelilingi sebuah padang segi empat tepat berukuran 120 m × 80 m sebanyak 5 pusingan. Hitung jumlah jarak lariannya dalam km.' `
    'Aina jogs 5 rounds around a rectangular field measuring 120 m × 80 m. Calculate her total running distance in km.' `
    @('1.0 km','4.0 km','2000 km','2.0 km') @('1.0 km','4.0 km','2000 km','2.0 km') 3 `
    '1 pusingan = 2(120 + 80) = 400 m. 5 pusingan = 5 × 400 = 2000 m = 2.0 km.' `
    '1 round = 2(120 + 80) = 400 m. 5 rounds = 5 × 400 = 2000 m = 2.0 km.' `
    'Kaedah 1: Kira Meter, Tukar ke km' 'Method 1: Find Metres, Convert to km' @(
        (Make-Step 1 1 '1 pusingan = 2(120 + 80) = 400 m.' '1 round = 2(120 + 80) = 400 m.' $d_q32 $d_q32 'P = 400 m' 'P = 400 m' 'Perimeter padang' 'Field perimeter'),
        (Make-Step 1 2 '5 pusingan = 5 × 400 = 2000 m.' '5 rounds = 5 × 400 = 2000 m.' $d_q32 $d_q32 '5 × 400 = 2000 m' '5 × 400 = 2000 m' 'Jumlah meter' 'Total metres'),
        (Make-Step 1 3 'Tukar ke km: 2000 ÷ 1000 = 2.0 km.' 'Convert to km: 2000 ÷ 1000 = 2.0 km.' $d_q32 $d_q32 '2000 ÷ 1000 = 2.0' '2000 ÷ 1000 = 2.0' '1 km = 1000 m' '1 km = 1000 m'),
        (Make-Step 1 4 'Jumlah jarak larian ialah 2.0 km.' 'Total running distance is 2.0 km.' $d_q32 $d_q32 '✓ 2.0 km' '✓ 2.0 km' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Tukar ke km Setiap Pusingan' 'Method 2: Convert Each Round to km' @(
        (Make-Step 2 1 '1 pusingan = 400 m = 0.4 km.' '1 round = 400 m = 0.4 km.' $d_q32 $d_q32 '1 pusingan = 0.4 km' '1 round = 0.4 km' 'Bahagi 1000' 'Divide by 1000'),
        (Make-Step 2 2 'Darab 5 pusingan: 5 × 0.4 km.' 'Multiply 5 rounds: 5 × 0.4 km.' $d_q32 $d_q32 '5 × 0.4' '5 × 0.4' '5 pusingan' '5 rounds'),
        (Make-Step 2 3 '5 × 0.4 = 2.0 km.' '5 × 0.4 = 2.0 km.' $d_q32 $d_q32 '2.0 km' '2.0 km' 'Hasil darab' 'Product'),
        (Make-Step 2 4 'Jawapannya 2.0 km.' 'Answer is 2.0 km.' $d_q32 $d_q32 '✓ 2.0 km' '✓ 2.0 km' 'Tepat' 'Exact')
    )))

# 33 (medium, 0)
$d_q33 = Svg-Square '18 m'
[void]$qs.Add((Make-Q 'sm-f1-p10a-33' $L5_id $L5_bm $L5_en 'medium' `
    'Plot segi empat sama bersisi 18 m, 2 lapis dawai, RM8/m' 'Square plot side 18 m, 2 wire layers, RM8/m' `
    'Sebuah plot tanaman berbentuk segi empat sama bersisi 18 m dipagar menggunakan 2 lapis dawai berduri. Jika kos dawai ialah RM8 semeter, hitung jumlah kosnya.' `
    'A square garden plot of side 18 m is fenced with 2 layers of barbed wire. If wire costs RM8 per metre, calculate the total cost.' `
    @('RM1152','RM576','RM288','RM144') @('RM1152','RM576','RM288','RM144') 0 `
    'Perimeter = 4 × 18 = 72 m. 2 lapis dawai = 2 × 72 = 144 m. Jumlah kos = 144 × RM8 = RM1152.' `
    'Perimeter = 4 × 18 = 72 m. 2 layers of wire = 2 × 72 = 144 m. Total cost = 144 × RM8 = RM1152.' `
    'Kaedah 1: Kira Panjang Dawai → Darab Kos' 'Method 1: Find Wire Length → Multiply Cost' @(
        (Make-Step 1 1 'Perimeter = 4 × 18 = 72 m.' 'Perimeter = 4 × 18 = 72 m.' $d_q33 $d_q33 'P = 72 m' 'P = 72 m' '1 lapis' '1 layer'),
        (Make-Step 1 2 '2 lapis dawai = 2 × 72 = 144 m.' '2 layers of wire = 2 × 72 = 144 m.' $d_q33 $d_q33 '2 × 72 = 144 m' '2 × 72 = 144 m' 'Jumlah dawai' 'Total wire'),
        (Make-Step 1 3 'Kos = 144 × RM8 = RM1152.' 'Cost = 144 × RM8 = RM1152.' $d_q33 $d_q33 '144 × 8 = RM1152' '144 × 8 = RM1152' 'Darab RM8' 'Multiply RM8'),
        (Make-Step 1 4 'Jumlah kos ialah RM1152.' 'Total cost is RM1152.' $d_q33 $d_q33 '✓ RM1152' '✓ RM1152' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Kos 1 Lapis → Darab 2 Lapis' 'Method 2: Cost of 1 Layer → Multiply by 2' @(
        (Make-Step 2 1 'Perimeter = 4 × 18 = 72 m.' 'Perimeter = 4 × 18 = 72 m.' $d_q33 $d_q33 'P = 72 m' 'P = 72 m' 'Sekeliling' 'Perimeter'),
        (Make-Step 2 2 'Kos 1 lapis = 72 × RM8 = RM576.' 'Cost of 1 layer = 72 × RM8 = RM576.' $d_q33 $d_q33 '72 × 8 = RM576' '72 × 8 = RM576' 'Satu pusingan' 'One layer'),
        (Make-Step 2 3 '2 lapis = 2 × RM576 = RM1152.' '2 layers = 2 × RM576 = RM1152.' $d_q33 $d_q33 '2 × 576 = RM1152' '2 × 576 = RM1152' 'Dua lapis' 'Two layers'),
        (Make-Step 2 4 'Jawapannya RM1152.' 'Answer is RM1152.' $d_q33 $d_q33 '✓ RM1152' '✓ RM1152' 'Tepat' 'Exact')
    )))

# 34 (hard, 1)
$d_q34 = Svg-LShape '20 m' '12 m' '8 m' '5 m' '12 m' '7 m'
[void]$qs.Add((Make-Q 'sm-f1-p10a-34' $L5_id $L5_bm $L5_en 'hard' `
    'Halaman bentuk-L: 20 m × 12 m, tiang setiap 4 m' 'L-shaped yard: 20 m × 12 m, posts every 4 m' `
    'Sebuah halaman bentuk-L berlebar penuh 20 m dan tinggi penuh 12 m hendak dipasangkan tiang lampu di sepanjang sempadan luarnya pada jarak sekata setiap 4 m. Berapakah bilangan tiang lampu yang diperlukan?' `
    'An L-shaped courtyard with full width 20 m and full height 12 m is to have lamp posts placed along its outer boundary at equal intervals of 4 m. How many lamp posts are needed?' `
    @('17','16','15','8') @('17','16','15','8') 1 `
    'Perimeter bentuk-L = 2(20 + 12) = 64 m. Kerana ini gelung tertutup (tiang pertama dan terakhir bertemu), bilangan tiang = 64 ÷ 4 = 16 tiang.' `
    'L-shape perimeter = 2(20 + 12) = 64 m. Because it is a closed loop (first and last meet), posts = 64 ÷ 4 = 16 posts.' `
    'Kaedah 1: Kira Perimeter Gelung Tertutup' 'Method 1: Closed-Loop Perimeter' @(
        (Make-Step 1 1 'Perimeter bentuk-L = 2(20 + 12) = 64 m.' 'L-shape perimeter = 2(20 + 12) = 64 m.' $d_q34 $d_q34 'P = 64 m' 'P = 64 m' 'Lilitan luar' 'Outer boundary'),
        (Make-Step 1 2 'Gelung tertutup: tidak perlu tambah 1.' 'Closed loop: do NOT add 1.' $d_q34 $d_q34 '64 ÷ 4' '64 ÷ 4' 'Bahagi jarak 4 m' 'Divide by 4 m'),
        (Make-Step 1 3 '64 ÷ 4 = 16 tiang.' '64 ÷ 4 = 16 posts.' $d_q34 $d_q34 '16 tiang' '16 posts' 'Hasil bahagi' 'Quotient'),
        (Make-Step 1 4 'Bilangan tiang lampu ialah 16.' 'Number of lamp posts is 16.' $d_q34 $d_q34 '✓ 16' '✓ 16' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Bilang Selang 4 m pada Gelung' 'Method 2: Count 4 m Intervals on Loop' @(
        (Make-Step 2 1 'Sisi: 20, 12, 8, 7, 12, 5 m (jumlah 64 m).' 'Sides: 20, 12, 8, 7, 12, 5 m (total 64 m).' $d_q34 $d_q34 '64 m jumlah' '64 m total' 'Semua selari' 'All parallel'),
        (Make-Step 2 2 'Setiap selang 4 m mengambil 1 tiang.' 'Each 4 m gap takes 1 post.' $d_q34 $d_q34 '16 selang 4 m' '16 gaps of 4 m' 'Tiada baki' 'No remainder'),
        (Make-Step 2 3 'Dalam gelung, bilangan tiang = bilangan selang = 16.' 'In a loop, posts = gaps = 16.' $d_q34 $d_q34 'Tiang = 16' 'Posts = 16' 'Sama bilangan' 'Equal count'),
        (Make-Step 2 4 'Jawapannya 16.' 'Answer is 16.' $d_q34 $d_q34 '✓ 16' '✓ 16' 'Tepat' 'Exact')
    )))

# 35 (hard, 2)
$d_q35 = '<rect x="46" y="58" width="112" height="68" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="52" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#93c5fd">18 m</text><text x="164" y="95" font-family="JetBrains Mono, monospace" font-size="9.5" font-weight="700" fill="#fde68a">?</text><text x="102" y="95" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="8.5" font-weight="700" fill="#cbd5e1">RM600 • RM12/m</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-35' $L5_id $L5_bm $L5_en 'hard' `
    'Bajet RM600, kadar RM12/m, pintu 4 m, panjang 18 m' 'Budget RM600, rate RM12/m, gate 4 m, length 18 m' `
    'Zaki mempunyai bajet tepat RM600 untuk memagar taman segi empat tepat berpanjang 18 m dengan pintu pagar 4 m. Jika kos pagar ialah RM12 semeter, berapakah lebar maksimum taman itu?' `
    'Zaki has an exact budget of RM600 to fence a rectangular garden 18 m long with a 4 m gate. If fencing costs RM12 per metre, what is the maximum width of the garden?' `
    @('7 m','11 m','9 m','25 m') @('7 m','11 m','9 m','25 m') 2 `
    'Panjang pagar dibeli = 600 ÷ 12 = 50 m. Tambah balik ruang pintu 4 m → perimeter penuh = 54 m. Lebar = (54 ÷ 2) − 18 = 27 − 18 = 9 m.' `
    'Fencing bought = 600 ÷ 12 = 50 m. Add back the 4 m gate → full perimeter = 54 m. Width = (54 ÷ 2) − 18 = 27 − 18 = 9 m.' `
    'Kaedah 1: Kerja Songsang dari Bajet' 'Method 1: Work Backwards from Budget' @(
        (Make-Step 1 1 'Panjang pagar = RM600 ÷ RM12 = 50 m.' 'Fence length = RM600 ÷ RM12 = 50 m.' $d_q35 $d_q35 'Pagar = 50 m' 'Fence = 50 m' 'Bahagi kadar' 'Divide by rate'),
        (Make-Step 1 2 'Perimeter penuh = 50 + 4 (pintu) = 54 m.' 'Full perimeter = 50 + 4 (gate) = 54 m.' $d_q35 $d_q35 'P = 54 m' 'P = 54 m' 'Tambah pintu' 'Add gate back'),
        (Make-Step 1 3 'Lebar = (54 ÷ 2) − 18 = 27 − 18 = 9 m.' 'Width = (54 ÷ 2) − 18 = 27 − 18 = 9 m.' $d_q35 $d_q35 '27 − 18 = 9 m' '27 − 18 = 9 m' 'Separuh − panjang' 'Half − length'),
        (Make-Step 1 4 'Lebar maksimum ialah 9 m.' 'Maximum width is 9 m.' $d_q35 $d_q35 '✓ 9 m' '✓ 9 m' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Persamaan Kos Pagar' 'Method 2: Fencing Cost Equation' @(
        (Make-Step 2 1 'Pagar = 2(18 + l) − 4 = 32 + 2l.' 'Fence = 2(18 + w) − 4 = 32 + 2w.' $d_q35 $d_q35 '12(32 + 2l) = 600' '12(32 + 2w) = 600' 'Bentukkan kos' 'Set cost eqn'),
        (Make-Step 2 2 'Bahagi 12: 32 + 2l = 50.' 'Divide by 12: 32 + 2w = 50.' $d_q35 $d_q35 '32 + 2l = 50' '32 + 2w = 50' 'Permudah' 'Simplify'),
        (Make-Step 2 3 '2l = 18 → l = 9 m.' '2w = 18 → w = 9 m.' $d_q35 $d_q35 'l = 9 m' 'w = 9 m' 'Selesai' 'Solve'),
        (Make-Step 2 4 'Jawapannya 9 m.' 'Answer is 9 m.' $d_q35 $d_q35 '✓ 9 m' '✓ 9 m' 'Tepat' 'Exact')
    )))

# 36 (hard, 3)
$d_q36 = '<rect x="52" y="54" width="100" height="72" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><text x="102" y="48" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#fde68a">p = 12, l = 8</text><text x="102" y="92" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">potong sudut 2×3</text>'
[void]$qs.Add((Make-Q 'sm-f1-p10a-36' $L5_id $L5_bm $L5_en 'hard' `
    'Kadbod 12 cm × 8 cm dipotong satu sudut 2 cm × 3 cm' 'Card 12 cm × 8 cm with 2 cm × 3 cm corner cut' `
    'Sekeping kadbod segi empat tepat berukuran 12 cm × 8 cm dipotong keluar satu sudutnya berukuran 2 cm × 3 cm. Berapakah perubahan pada perimeternya?' `
    'A 12 cm × 8 cm rectangular card has a 2 cm × 3 cm piece cut out from one corner. How does its perimeter change?' `
    @('Berkurang 10 cm','Berkurang 5 cm','Bertambah 5 cm','Tidak berubah (kekal 40 cm)') @('Decreases by 10 cm','Decreases by 5 cm','Increases by 5 cm','Unchanged (remains 40 cm)') 3 `
    'Memotong satu sudut segi empat tepat menggantikan 2 cm + 3 cm tepi asal dengan 2 cm + 3 cm tepi baharu di dalam, jadi perimeter kekal 2(12 + 8) = 40 cm.' `
    'Cutting a corner replaces the original 2 cm + 3 cm outer edges with new 2 cm + 3 cm inner edges, so the perimeter stays 2(12 + 8) = 40 cm.' `
    'Kaedah 1: Kira Sebelum & Selepas Potong' 'Method 1: Calculate Before & After Cut' @(
        (Make-Step 1 1 'Perimeter asal = 2(12 + 8) = 40 cm.' 'Original perimeter = 2(12 + 8) = 40 cm.' $d_q36 $d_q36 'Asal = 40 cm' 'Before = 40 cm' 'Sebelum potong' 'Before cut'),
        (Make-Step 1 2 'Sisi selepas potong: 12, 8, 9, 2, 3, 6.' 'Sides after cut: 12, 8, 9, 2, 3, 6.' $d_q36 $d_q36 '12+8+9+2+3+6' '12+8+9+2+3+6' 'Bentuk-L baharu' 'New L-shape'),
        (Make-Step 1 3 'Jumlah baharu = 40 cm (tiada beza).' 'New total = 40 cm (no difference).' $d_q36 $d_q36 '40 − 40 = 0' '40 − 40 = 0' 'Sama nilai' 'Same value'),
        (Make-Step 1 4 'Perimeter tidak berubah (kekal 40 cm).' 'Perimeter is unchanged (remains 40 cm).' $d_q36 $d_q36 '✓ Kekal 40 cm' '✓ Unchanged 40 cm' 'Disahkan' 'Confirmed')
    ) `
    'Kaedah 2: Prinsip Tolak Keluar' 'Method 2: Push-Out Principle' @(
        (Make-Step 2 1 'Sudut hilang 2 cm & 3 cm di luar.' 'Corner loses 2 cm & 3 cm outside.' $d_q36 $d_q36 'Hilang: 2 + 3' 'Lost: 2 + 3' 'Tepi lama' 'Old edges'),
        (Make-Step 2 2 'Potongan wujudkan 2 cm & 3 cm di dalam.' 'Cut creates 2 cm & 3 cm inside.' $d_q36 $d_q36 'Tambah: 2 + 3' 'Gained: 2 + 3' 'Tepi baharu' 'New edges'),
        (Make-Step 2 3 'Hilang 5 cm, tambah 5 cm → perubahan sifar.' 'Lose 5 cm, gain 5 cm → zero change.' $d_q36 $d_q36 '−5 + 5 = 0' '−5 + 5 = 0' 'Saling mansuh' 'Cancels out'),
        (Make-Step 2 4 'Jawapannya tidak berubah (kekal 40 cm).' 'Answer is unchanged (remains 40 cm).' $d_q36 $d_q36 '✓ Kekal 40 cm' '✓ Unchanged 40 cm' 'Tepat' 'Exact')
    )))

# Generators (5)
$d_g1 = Svg-Rect '{{p}} cm' '{{l}} cm'
$d_g2 = Svg-RegPoly 'n = {{n}}' 's = {{s}} cm'
$d_g3q = Svg-LShape '{{w}} cm' '{{h}} cm' '{{a}} cm' '{{b}} cm' '?' '?'
$d_g3a = Svg-LShape '{{w}} cm' '{{h}} cm' '{{a}} cm' '{{b}} cm' '{{missH}} cm' '{{missV}} cm'
$d_g4 = Svg-Rect '{{p}} cm' '?'
$d_g5 = '<rect x="46" y="54" width="112" height="72" fill="#1d4ed8" fill-opacity="0.24" stroke="#38bdf8" stroke-width="2.2"/><line x1="88" y1="126" x2="116" y2="126" stroke="#0f172a" stroke-width="4"/><text x="102" y="48" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">{{p}} m</text><text x="164" y="94" font-family="JetBrains Mono, monospace" font-size="9" font-weight="700" fill="#93c5fd">{{l}} m</text><text x="102" y="139" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="8.5" font-weight="700" fill="#fca5a5">pintu {{g}} m</text>'

$generators = @(
    [ordered]@{
        id = 'gen-10a-segiempat-tepat'
        subtopic_id = $L2_id
        subtopic_label = [ordered]@{ bm = $L2_bm; en = $L2_en }
        difficulty = 'easy'
        params = [ordered]@{
            p = [ordered]@{ type = 'pick'; values = @(12,15,18,21,24) }
            l = [ordered]@{ type = 'pick'; values = @(5,7,9,10) }
            sumPL = [ordered]@{ expr = 'p + l' }
            twoP = [ordered]@{ expr = '2 * p' }
            twoL = [ordered]@{ expr = '2 * l' }
            ans = [ordered]@{ expr = '2 * sumPL' }
            d1 = [ordered]@{ expr = 'sumPL' }
            d2 = [ordered]@{ expr = 'p * l' }
            d3 = [ordered]@{ expr = 'twoP + l' }
        }
        scratchEquation = [ordered]@{ bm = 'Segi empat tepat: p = {{p}} cm, l = {{l}} cm'; en = 'Rectangle: l = {{p}} cm, w = {{l}} cm' }
        prompt = [ordered]@{
            bm = 'Hitung perimeter sebuah segi empat tepat yang mempunyai panjang {{p}} cm dan lebar {{l}} cm.'
            en = 'Calculate the perimeter of a rectangle with length {{p}} cm and width {{l}} cm.'
        }
        answer = '{{ans}} cm'
        explain = [ordered]@{
            bm = 'Perimeter = 2({{p}} + {{l}}) = 2({{sumPL}}) = {{ans}} cm.'
            en = 'Perimeter = 2({{p}} + {{l}}) = 2({{sumPL}}) = {{ans}} cm.'
        }
        methods = [ordered]@{
            m1 = [ordered]@{
                title = [ordered]@{ bm = 'Kaedah 1: Rumus 2(p + l)'; en = 'Method 1: Formula 2(l + w)' }
                steps = @(
                    (Make-Step 1 1 'Bentuk 2({{p}} + {{l}}).' 'Set 2({{p}} + {{l}}).' $d_g1 $d_g1 '2({{p}} + {{l}})' '2({{p}} + {{l}})' 'Rumus luar' 'Outer formula'),
                    (Make-Step 1 2 'Tambah: {{p}} + {{l}} = {{sumPL}} cm.' 'Add: {{p}} + {{l}} = {{sumPL}} cm.' $d_g1 $d_g1 '2 × {{sumPL}}' '2 × {{sumPL}}' 'Separuh lilitan' 'Half perimeter'),
                    (Make-Step 1 3 'Darab 2: 2 × {{sumPL}} = {{ans}} cm.' 'Multiply by 2: 2 × {{sumPL}} = {{ans}} cm.' $d_g1 $d_g1 '{{ans}} cm' '{{ans}} cm' 'Hasil darab' 'Product'),
                    (Make-Step 1 4 'Perimeter ialah {{ans}} cm.' 'Perimeter is {{ans}} cm.' $d_g1 $d_g1 '✓ {{ans}} cm' '✓ {{ans}} cm' 'Disahkan' 'Confirmed')
                )
            }
            m2 = [ordered]@{
                title = [ordered]@{ bm = 'Kaedah 2: Tambah Sisi Bertentangan'; en = 'Method 2: Add Opposite Sides' }
                steps = @(
                    (Make-Step 2 1 'Dua panjang: {{p}} + {{p}} = {{twoP}} cm.' 'Two lengths: {{p}} + {{p}} = {{twoP}} cm.' $d_g1 $d_g1 '2p = {{twoP}} cm' '2l = {{twoP}} cm' 'Atas &amp; bawah' 'Top &amp; bottom'),
                    (Make-Step 2 2 'Dua lebar: {{l}} + {{l}} = {{twoL}} cm.' 'Two widths: {{l}} + {{l}} = {{twoL}} cm.' $d_g1 $d_g1 '2l = {{twoL}} cm' '2w = {{twoL}} cm' 'Kiri &amp; kanan' 'Left &amp; right'),
                    (Make-Step 2 3 'Tambah: {{twoP}} + {{twoL}} = {{ans}} cm.' 'Add: {{twoP}} + {{twoL}} = {{ans}} cm.' $d_g1 $d_g1 '{{twoP}} + {{twoL}} = {{ans}}' '{{twoP}} + {{twoL}} = {{ans}}' 'Jumlah 4 sisi' 'Sum 4 sides'),
                    (Make-Step 2 4 'Jawapannya {{ans}} cm.' 'Answer is {{ans}} cm.' $d_g1 $d_g1 '✓ {{ans}} cm' '✓ {{ans}} cm' 'Tepat' 'Exact')
                )
            }
        }
        count = 2
        options = @(
            [ordered]@{ bm = '{{ans}} cm'; en = '{{ans}} cm' },
            [ordered]@{ bm = '{{d1}} cm'; en = '{{d1}} cm' },
            [ordered]@{ bm = '{{d2}} cm'; en = '{{d2}} cm' },
            [ordered]@{ bm = '{{d3}} cm'; en = '{{d3}} cm' }
        )
        answerIndex = 0
    },
    [ordered]@{
        id = 'gen-10a-poligon-sekata'
        subtopic_id = $L2_id
        subtopic_label = [ordered]@{ bm = $L2_bm; en = $L2_en }
        difficulty = 'easy'
        params = [ordered]@{
            n = [ordered]@{ type = 'pick'; values = @(5,6,7,8,9) }
            s = [ordered]@{ type = 'pick'; values = @(4,6,7,9,11) }
            ans = [ordered]@{ expr = 'n * s' }
            d1 = [ordered]@{ expr = '(n - 1) * s' }
            d2 = [ordered]@{ expr = '(n + 1) * s' }
            d3 = [ordered]@{ expr = 'n + s' }
        }
        scratchEquation = [ordered]@{ bm = 'Poligon sekata: {{n}} sisi, s = {{s}} cm'; en = 'Regular polygon: {{n}} sides, s = {{s}} cm' }
        prompt = [ordered]@{
            bm = 'Sebuah poligon sekata mempunyai {{n}} sisi yang sama panjang. Jika setiap sisi berukuran {{s}} cm, cari perimeternya.'
            en = 'A regular polygon has {{n}} equal sides. If each side measures {{s}} cm, find its perimeter.'
        }
        answer = '{{ans}} cm'
        explain = [ordered]@{
            bm = 'Semua {{n}} sisi sama panjang: P = {{n}} × {{s}} = {{ans}} cm.'
            en = 'All {{n}} sides are equal: P = {{n}} × {{s}} = {{ans}} cm.'
        }
        methods = [ordered]@{
            m1 = [ordered]@{
                title = [ordered]@{ bm = 'Kaedah 1: Rumus P = n × s'; en = 'Method 1: Formula P = n × s' }
                steps = @(
                    (Make-Step 1 1 'Bilangan sisi n = {{n}}, sisi s = {{s}} cm.' 'Sides n = {{n}}, side s = {{s}} cm.' $d_g2 $d_g2 'P = {{n}} × {{s}}' 'P = {{n}} × {{s}}' 'Semua sisi sama' 'All sides equal'),
                    (Make-Step 1 2 'Darabkan bilangan sisi dengan panjang sisi.' 'Multiply side count by side length.' $d_g2 $d_g2 '{{n}} × {{s}}' '{{n}} × {{s}}' 'Operasi darab' 'Multiplication'),
                    (Make-Step 1 3 '{{n}} × {{s}} = {{ans}} cm.' '{{n}} × {{s}} = {{ans}} cm.' $d_g2 $d_g2 '{{ans}} cm' '{{ans}} cm' 'Hasil darab' 'Product'),
                    (Make-Step 1 4 'Perimeter ialah {{ans}} cm.' 'Perimeter is {{ans}} cm.' $d_g2 $d_g2 '✓ {{ans}} cm' '✓ {{ans}} cm' 'Disahkan' 'Confirmed')
                )
            }
            m2 = [ordered]@{
                title = [ordered]@{ bm = 'Kaedah 2: Pecah kepada (n − 1) + 1'; en = 'Method 2: Split into (n − 1) + 1' }
                steps = @(
                    (Make-Step 2 1 'Ambil ({{n}} − 1) sisi dahulu.' 'Take ({{n}} − 1) sides first.' $d_g2 $d_g2 '{{d1}} cm' '{{d1}} cm' 'Kurang 1 sisi' 'One side less'),
                    (Make-Step 2 2 'Tambah 1 sisi terakhir ({{s}} cm).' 'Add the last side ({{s}} cm).' $d_g2 $d_g2 '{{d1}} + {{s}}' '{{d1}} + {{s}}' 'Lengkap {{n}} sisi' 'All {{n}} sides'),
                    (Make-Step 2 3 '{{d1}} + {{s}} = {{ans}} cm.' '{{d1}} + {{s}} = {{ans}} cm.' $d_g2 $d_g2 '{{ans}} cm' '{{ans}} cm' 'Jumlah akhir' 'Final sum'),
                    (Make-Step 2 4 'Jawapannya {{ans}} cm.' 'Answer is {{ans}} cm.' $d_g2 $d_g2 '✓ {{ans}} cm' '✓ {{ans}} cm' 'Tepat' 'Exact')
                )
            }
        }
        count = 2
        options = @(
            [ordered]@{ bm = '{{d1}} cm'; en = '{{d1}} cm' },
            [ordered]@{ bm = '{{ans}} cm'; en = '{{ans}} cm' },
            [ordered]@{ bm = '{{d2}} cm'; en = '{{d2}} cm' },
            [ordered]@{ bm = '{{d3}} cm'; en = '{{d3}} cm' }
        )
        answerIndex = 1
    },
    [ordered]@{
        id = 'gen-10a-bentuk-l'
        subtopic_id = $L3_id
        subtopic_label = [ordered]@{ bm = $L3_bm; en = $L3_en }
        difficulty = 'medium'
        params = [ordered]@{
            w = [ordered]@{ type = 'pick'; values = @(12,14,16,18) }
            h = [ordered]@{ type = 'pick'; values = @(10,12,14,16) }
            a = [ordered]@{ type = 'pick'; values = @(5,7) }
            b = [ordered]@{ type = 'pick'; values = @(4,6) }
            missH = [ordered]@{ expr = 'w - a' }
            missV = [ordered]@{ expr = 'h - b' }
            sumKnown = [ordered]@{ expr = 'w + h + a + b' }
            ans = [ordered]@{ expr = '2 * (w + h)' }
            d1 = [ordered]@{ expr = 'sumKnown' }
            d2 = [ordered]@{ expr = 'sumKnown + missH' }
            d3 = [ordered]@{ expr = 'ans + a' }
        }
        scratchEquation = [ordered]@{ bm = 'Bentuk-L: tapak {{w}} cm, kiri {{h}} cm, atas {{a}} cm, kanan {{b}} cm'; en = 'L-shape: base {{w}} cm, left {{h}} cm, top {{a}} cm, right {{b}} cm' }
        prompt = [ordered]@{
            bm = 'Sebuah bentuk-L mempunyai tapak {{w}} cm, tinggi kiri {{h}} cm, sisi atas {{a}} cm, dan sisi kanan {{b}} cm. Hitung perimeternya.'
            en = 'An L-shape has a base of {{w}} cm, left height {{h}} cm, top edge {{a}} cm, and right edge {{b}} cm. Calculate its perimeter.'
        }
        answer = '{{ans}} cm'
        explain = [ordered]@{
            bm = 'Sisi hilang mendatar = {{w}} − {{a}} = {{missH}} cm; menegak = {{h}} − {{b}} = {{missV}} cm. Jumlah = {{ans}} cm.'
            en = 'Missing horizontal = {{w}} − {{a}} = {{missH}} cm; vertical = {{h}} − {{b}} = {{missV}} cm. Total = {{ans}} cm.'
        }
        methods = [ordered]@{
            m1 = [ordered]@{
                title = [ordered]@{ bm = 'Kaedah 1: Cari Dua Sisi Hilang'; en = 'Method 1: Find Both Missing Sides' }
                steps = @(
                    (Make-Step 1 1 'Sisi mendatar hilang = {{w}} − {{a}} = {{missH}}.' 'Missing horizontal = {{w}} − {{a}} = {{missH}}.' $d_g3q $d_g3q '{{w}} − {{a}} = {{missH}} cm' '{{w}} − {{a}} = {{missH}} cm' 'Tolak selari' 'Subtract parallel'),
                    (Make-Step 1 2 'Sisi menegak hilang = {{h}} − {{b}} = {{missV}}.' 'Missing vertical = {{h}} − {{b}} = {{missV}}.' $d_g3a $d_g3a '{{h}} − {{b}} = {{missV}} cm' '{{h}} − {{b}} = {{missV}} cm' 'Lengkap 6 sisi' 'All 6 sides'),
                    (Make-Step 1 3 'Tambah semua 6 sisi: jumlah = {{ans}} cm.' 'Add all 6 sides: total = {{ans}} cm.' $d_g3a $d_g3a 'Jumlah = {{ans}} cm' 'Total = {{ans}} cm' 'Sempadan luar' 'Outer boundary'),
                    (Make-Step 1 4 'Perimeter ialah {{ans}} cm.' 'Perimeter is {{ans}} cm.' $d_g3a $d_g3a '✓ {{ans}} cm' '✓ {{ans}} cm' 'Disahkan' 'Confirmed')
                )
            }
            m2 = [ordered]@{
                title = [ordered]@{ bm = 'Kaedah 2: Tolak Keluar ke Segi Empat'; en = 'Method 2: Push-Out to Rectangle' }
                steps = @(
                    (Make-Step 2 1 'Dimensi penuh ialah {{w}} cm dan {{h}} cm.' 'Full dimensions are {{w}} cm and {{h}} cm.' $d_g3q $d_g3q '2({{w}} + {{h}})' '2({{w}} + {{h}})' 'Sifat bentuk-L' 'L-shape rule'),
                    (Make-Step 2 2 'Tambah: {{w}} + {{h}}.' 'Add: {{w}} + {{h}}.' $d_g3q $d_g3q '{{w}} + {{h}}' '{{w}} + {{h}}' 'Separuh lilitan' 'Half perimeter'),
                    (Make-Step 2 3 'Darab 2: 2({{w}} + {{h}}) = {{ans}} cm.' 'Multiply by 2: 2({{w}} + {{h}}) = {{ans}} cm.' $d_g3a $d_g3a '{{ans}} cm' '{{ans}} cm' 'Hasil darab' 'Product'),
                    (Make-Step 2 4 'Jawapannya {{ans}} cm.' 'Answer is {{ans}} cm.' $d_g3a $d_g3a '✓ {{ans}} cm' '✓ {{ans}} cm' 'Tepat' 'Exact')
                )
            }
        }
        count = 2
        options = @(
            [ordered]@{ bm = '{{d1}} cm'; en = '{{d1}} cm' },
            [ordered]@{ bm = '{{d2}} cm'; en = '{{d2}} cm' },
            [ordered]@{ bm = '{{ans}} cm'; en = '{{ans}} cm' },
            [ordered]@{ bm = '{{d3}} cm'; en = '{{d3}} cm' }
        )
        answerIndex = 2
    },
    [ordered]@{
        id = 'gen-10a-cari-sisi'
        subtopic_id = $L4_id
        subtopic_label = [ordered]@{ bm = $L4_bm; en = $L4_en }
        difficulty = 'medium'
        params = [ordered]@{
            p = [ordered]@{ type = 'pick'; values = @(9,11,13,15,17) }
            ans = [ordered]@{ type = 'pick'; values = @(4,5,6,7,8) }
            twoP = [ordered]@{ expr = '2 * p' }
            halfP = [ordered]@{ expr = 'p + ans' }
            peri = [ordered]@{ expr = '2 * halfP' }
            rem = [ordered]@{ expr = 'peri - twoP' }
            d1 = [ordered]@{ expr = 'peri - p' }
            d2 = [ordered]@{ expr = 'rem' }
            d3 = [ordered]@{ expr = 'ans + 2' }
        }
        scratchEquation = [ordered]@{ bm = 'Segi empat tepat: P = {{peri}} cm, panjang = {{p}} cm'; en = 'Rectangle: P = {{peri}} cm, length = {{p}} cm' }
        prompt = [ordered]@{
            bm = 'Perimeter sebuah segi empat tepat ialah {{peri}} cm. Jika panjangnya ialah {{p}} cm, cari lebarnya.'
            en = 'The perimeter of a rectangle is {{peri}} cm. If its length is {{p}} cm, find its width.'
        }
        answer = '{{ans}} cm'
        explain = [ordered]@{
            bm = 'Separuh perimeter = {{peri}} ÷ 2 = {{halfP}} cm. Lebar = {{halfP}} − {{p}} = {{ans}} cm.'
            en = 'Half perimeter = {{peri}} ÷ 2 = {{halfP}} cm. Width = {{halfP}} − {{p}} = {{ans}} cm.'
        }
        methods = [ordered]@{
            m1 = [ordered]@{
                title = [ordered]@{ bm = 'Kaedah 1: Bahagi 2 Dahulu (P ÷ 2)'; en = 'Method 1: Divide by 2 First (P ÷ 2)' }
                steps = @(
                    (Make-Step 1 1 'Bahagi perimeter dengan 2: {{peri}} ÷ 2 = {{halfP}}.' 'Divide perimeter by 2: {{peri}} ÷ 2 = {{halfP}}.' $d_g4 $d_g4 'p + l = {{halfP}}' 'l + w = {{halfP}}' 'Separuh lilitan' 'Half perimeter'),
                    (Make-Step 1 2 'Tolak panjang {{p}} cm.' 'Subtract length {{p}} cm.' $d_g4 $d_g4 '{{halfP}} − {{p}}' '{{halfP}} − {{p}}' 'Cari lebar' 'Find width'),
                    (Make-Step 1 3 '{{halfP}} − {{p}} = {{ans}} cm.' '{{halfP}} − {{p}} = {{ans}} cm.' $d_g4 $d_g4 '{{ans}} cm' '{{ans}} cm' 'Hasil tolak' 'Difference'),
                    (Make-Step 1 4 'Lebar ialah {{ans}} cm.' 'Width is {{ans}} cm.' $d_g4 $d_g4 '✓ {{ans}} cm' '✓ {{ans}} cm' 'Disahkan' 'Confirmed')
                )
            }
            m2 = [ordered]@{
                title = [ordered]@{ bm = 'Kaedah 2: Tolak 2 Panjang, Bahagi 2'; en = 'Method 2: Subtract 2 Lengths, Divide by 2' }
                steps = @(
                    (Make-Step 2 1 'Dua panjang = 2 × {{p}} = {{twoP}} cm.' 'Two lengths = 2 × {{p}} = {{twoP}} cm.' $d_g4 $d_g4 '2 × {{p}} = {{twoP}}' '2 × {{p}} = {{twoP}}' 'Atas &amp; bawah' 'Top &amp; bottom'),
                    (Make-Step 2 2 'Baki 2 lebar = {{peri}} − {{twoP}} = {{rem}} cm.' 'Remaining 2 widths = {{peri}} − {{twoP}} = {{rem}} cm.' $d_g4 $d_g4 '2l = {{rem}} cm' '2w = {{rem}} cm' 'Tolak {{twoP}}' 'Subtract {{twoP}}'),
                    (Make-Step 2 3 'Bahagi 2: {{rem}} ÷ 2 = {{ans}} cm.' 'Divide by 2: {{rem}} ÷ 2 = {{ans}} cm.' $d_g4 $d_g4 '{{ans}} cm' '{{ans}} cm' 'Satu lebar' 'One width'),
                    (Make-Step 2 4 'Jawapannya {{ans}} cm.' 'Answer is {{ans}} cm.' $d_g4 $d_g4 '✓ {{ans}} cm' '✓ {{ans}} cm' 'Tepat' 'Exact')
                )
            }
        }
        count = 2
        options = @(
            [ordered]@{ bm = '{{d1}} cm'; en = '{{d1}} cm' },
            [ordered]@{ bm = '{{d2}} cm'; en = '{{d2}} cm' },
            [ordered]@{ bm = '{{d3}} cm'; en = '{{d3}} cm' },
            [ordered]@{ bm = '{{ans}} cm'; en = '{{ans}} cm' }
        )
        answerIndex = 3
    },
    [ordered]@{
        id = 'gen-10a-pagar-kos'
        subtopic_id = $L5_id
        subtopic_label = [ordered]@{ bm = $L5_bm; en = $L5_en }
        difficulty = 'hard'
        params = [ordered]@{
            p = [ordered]@{ type = 'pick'; values = @(14,16,18,20) }
            l = [ordered]@{ type = 'pick'; values = @(8,10,12) }
            g = [ordered]@{ type = 'pick'; values = @(2,3,4) }
            k = [ordered]@{ type = 'pick'; values = @(10,12,15) }
            peri = [ordered]@{ expr = '2 * (p + l)' }
            fenceLen = [ordered]@{ expr = 'peri - g' }
            ans = [ordered]@{ expr = 'fenceLen * k' }
            d1 = [ordered]@{ expr = 'peri * k' }
            d2 = [ordered]@{ expr = '(peri + g) * k' }
            d3 = [ordered]@{ expr = 'fenceLen * (k - 2)' }
        }
        scratchEquation = [ordered]@{ bm = 'Taman {{p}} m × {{l}} m, pintu {{g}} m, kos RM{{k}}/m'; en = 'Garden {{p}} m × {{l}} m, gate {{g}} m, cost RM{{k}}/m' }
        prompt = [ordered]@{
            bm = 'Sebuah taman segi empat tepat berukuran {{p}} m × {{l}} m hendak dipagar sekeliling dengan meninggalkan pintu pagar selebar {{g}} m. Jika kos pagar ialah RM{{k}} semeter, hitung jumlah kosnya.'
            en = 'A rectangular garden measuring {{p}} m × {{l}} m is to be fenced around, leaving a {{g}} m opening for a gate. If fencing costs RM{{k}} per metre, calculate the total cost.'
        }
        answer = 'RM{{ans}}'
        explain = [ordered]@{
            bm = 'Perimeter = 2({{p}} + {{l}}) = {{peri}} m. Panjang pagar = {{peri}} − {{g}} = {{fenceLen}} m. Kos = {{fenceLen}} × RM{{k}} = RM{{ans}}.'
            en = 'Perimeter = 2({{p}} + {{l}}) = {{peri}} m. Fence length = {{peri}} − {{g}} = {{fenceLen}} m. Cost = {{fenceLen}} × RM{{k}} = RM{{ans}}.'
        }
        methods = [ordered]@{
            m1 = [ordered]@{
                title = [ordered]@{ bm = 'Kaedah 1: Cari Panjang Pagar → Darab Kos'; en = 'Method 1: Find Fence Length → Multiply Cost' }
                steps = @(
                    (Make-Step 1 1 'Perimeter penuh = 2({{p}} + {{l}}) = {{peri}} m.' 'Full perimeter = 2({{p}} + {{l}}) = {{peri}} m.' $d_g5 $d_g5 'P = {{peri}} m' 'P = {{peri}} m' 'Sekeliling taman' 'Around garden'),
                    (Make-Step 1 2 'Tolak pintu pagar {{g}} m: {{peri}} − {{g}} = {{fenceLen}} m.' 'Subtract {{g}} m gate: {{peri}} − {{g}} = {{fenceLen}} m.' $d_g5 $d_g5 'Pagar = {{fenceLen}} m' 'Fence = {{fenceLen}} m' 'Tanpa pintu' 'Without gate'),
                    (Make-Step 1 3 'Kos = {{fenceLen}} × RM{{k}} = RM{{ans}}.' 'Cost = {{fenceLen}} × RM{{k}} = RM{{ans}}.' $d_g5 $d_g5 'RM{{ans}}' 'RM{{ans}}' 'Darab kadar' 'Multiply rate'),
                    (Make-Step 1 4 'Jumlah kos ialah RM{{ans}}.' 'Total cost is RM{{ans}}.' $d_g5 $d_g5 '✓ RM{{ans}}' '✓ RM{{ans}}' 'Disahkan' 'Confirmed')
                )
            }
            m2 = [ordered]@{
                title = [ordered]@{ bm = 'Kaedah 2: Kos Penuh − Kos Pintu Pagar'; en = 'Method 2: Full Cost − Gate Saving' }
                steps = @(
                    (Make-Step 2 1 'Perimeter penuh = {{peri}} m.' 'Full perimeter = {{peri}} m.' $d_g5 $d_g5 'P = {{peri}} m' 'P = {{peri}} m' 'Lilitan penuh' 'Full perimeter'),
                    (Make-Step 2 2 'Kos tanpa pintu = {{peri}} × RM{{k}} = RM{{d1}}.' 'Cost without gate = {{peri}} × RM{{k}} = RM{{d1}}.' $d_g5 $d_g5 'Penuh = RM{{d1}}' 'Full = RM{{d1}}' 'Andaian penuh' 'If no gate'),
                    (Make-Step 2 3 'Tolak kos ruang pintu ({{g}} × {{k}}): RM{{ans}}.' 'Subtract gate saving ({{g}} × {{k}}): RM{{ans}}.' $d_g5 $d_g5 'RM{{ans}}' 'RM{{ans}}' 'Tolak pintu' 'Minus gate'),
                    (Make-Step 2 4 'Jawapannya RM{{ans}}.' 'Answer is RM{{ans}}.' $d_g5 $d_g5 '✓ RM{{ans}}' '✓ RM{{ans}}' 'Tepat' 'Exact')
                )
            }
        }
        count = 2
        options = @(
            [ordered]@{ bm = 'RM{{d1}}'; en = 'RM{{d1}}' },
            [ordered]@{ bm = 'RM{{ans}}'; en = 'RM{{ans}}' },
            [ordered]@{ bm = 'RM{{d2}}'; en = 'RM{{d2}}' },
            [ordered]@{ bm = 'RM{{d3}}'; en = 'RM{{d3}}' }
        )
        answerIndex = 1
    }
)

$data = [ordered]@{
    meta = [ordered]@{
        id = 'math-f1-bab10a-perimeter'
        grade = [ordered]@{ bm = 'Tingkatan 1'; en = 'Form 1' }
        subject = [ordered]@{ bm = 'Matematik (KSSM)'; en = 'Mathematics (KSSM)' }
        chapterNo = '10A'
        chapter = [ordered]@{ bm = 'Bab 10A'; en = 'Chapter 10A' }
        chapterTitle = [ordered]@{ bm = 'Perimeter'; en = 'Perimeter' }
        title = [ordered]@{ bm = 'Perimeter'; en = 'Perimeter' }
        subtitle = [ordered]@{
            bm = 'Kuasai asas sempadan luar & unit, perimeter bentuk asas & poligon sekata, bentuk gabungan, sisi hilang algebra, anggaran grid & aplikasi pagar.'
            en = 'Master outer boundaries & units, basic shapes & regular polygons, composite shapes, missing sides & algebra, grid estimation & fencing problems.'
        }
        notes = $notes
    }
    questions = $qs
    generators = $generators
}

$json = $data | ConvertTo-Json -Depth 20
$json = $json.Replace('\u003c', '<').Replace('\u003e', '>').Replace('\u0026', '&')
$outFile = Join-Path $PWD 'data-sm\tingkatan1-bab10a-perimeter.json'
[System.IO.File]::WriteAllText($outFile, $json + "`n", (New-Object System.Text.UTF8Encoding($false)))
Write-Output "Generated $outFile ($($qs.Count) static questions, $($generators.Count) generators)"
