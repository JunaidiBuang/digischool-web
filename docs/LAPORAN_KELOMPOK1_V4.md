# Laporan Penyeragaman Kelompok 1 Tahun 2 ke Piawaian v4.0

**Tarikh:** 12 Disember 2026  
**Rujukan Piawaian:** `docs/MASTERPLAN_V4.md`, `Kuiz/kuiz_wang_tahun2.html`, dan `Kuiz/kuiz_ukuran_tahun2.html`

---

## Ringkasan Pengesahan Statik (PowerShell)

| Fail | Bil. Kad Unik | `topic_slug` (`ds_attempts`) | Keseimbangan `{ }` | Kanvas 2 Lapisan | Enjin `Set()` + Imbang A–D | Modal 2 Kaedah + Nota |
| :--- | :---: | :--- | :---: | :---: | :---: | :---: |
| `Kuiz/kuiz_nombor_tahun2.html` | 28 | `nombor-t2` | `420/420` | Lulus | Lulus | Lulus |
| `Kuiz/kuiz_bundar_tahun2.html` | 26 | `bundar-t2` | `323/323` | Lulus | Lulus | Lulus |
| `Kuiz/kuiz_tambah_tolak_tahun2.html` | 26 | `tambah-tolak-t2` | `390/390` | Lulus | Lulus | Lulus |
| `Kuiz/kuiz_darab_bahagi_tahun2.html` | 28 | `darab-bahagi-t2` | `408/408` | Lulus | Lulus | Lulus |

---

## Perincian Perubahan Setiap Fail

### 1. `Kuiz/kuiz_nombor_tahun2.html` (Nombor Bulat hingga 1 000)
- **Bahagian/Fungsi Lama Diganti/Dibuang:**
  - Enjin lama `buildNumberDeck()`, `generateQuestion()`, `openWrongModal()`, `toggleDeepTutorial()`, `openTheoryModal()`, `applyLanguageUI()`, `setLang()`, `setMode()`, `recordQuizAttempt()`, `showSummary()`, dan `renderAnimatedStepSVG()`.
- **Perkara Baharu Ditambah/Dibaiki:**
  - Enjin v4.0 penuh (`FULL_DECK` 28 kad unik meliputi membaca/menulis angka, blok asas 10, nilai tempat vs nilai digit, sifar di tengah, `1 000`, cerakinan, perbandingan & pola nombor).
  - Kocokan `fisherYatesShuffle()`, pembina pilihan `buildUniqueOptions()` berasaskan `Set()`, pengimbang `prevCorrectPositions`, serta sifar kebocoran jawapan pada rajah blok asas 10 dan carta nilai tempat.
  - Kertas Conteng 2 lapisan (`templateCanvas` + `drawCanvas` dengan `destination-out`) untuk templat Nilai Tempat, Cerakinan, dan Pola Nombor (atau grid kosong dalam Mod Cabaran 35s).
  - Modal Pembetulan 2 Kaedah (`correctionModal`) 4 langkah + *typewriter* + `⏸ Jeda / ▶ Sambung` + `↻ Ulang Langkah / Animasi` + Nota Konsep bergambar (`notesModal`) dengan jadual `10 sa = 1 puluh`, `10 puluh = 1 ratus`, `10 ratus = 1 ribu` dan amaran Nilai Tempat vs Nilai Digit.
- **Item Berisiko / Semakan Manual di Pelayar:**
  - Semak susunan blok asas 10 (`renderBaseTenSVG`) pada skrin telefon sempit (< 360px) dan uji pemadam `destination-out` di atas templat Nilai Tempat.

### 2. `Kuiz/kuiz_bundar_tahun2.html` (Bundarkan kepada Puluh & Ratus Terdekat)
- **Bahagian/Fungsi Lama Diganti/Dibuang:**
  - Enjin lama `buildRoundDeck()`, `generateQuestion()`, `openWrongModal()`, `toggleDeepTutorial()`, `openTheoryModal()`, `applyLanguageUI()`, `setLang()`, `setMode()`, `recordQuizAttempt()`, dan `showSummary()`.
- **Perkara Baharu Ditambah/Dibaiki:**
  - Enjin v4.0 penuh (`FULL_DECK` 26 kad unik meliputi bundar puluh terdekat, ratus terdekat termasuk bawa naik `196 → 200` dan `962 → 1 000`, serta 6 soalan songsangan/KBAT julat bundaran).
  - 2 kaedah pembetulan visual: **Kaedah 1** (`renderTargetRoundSVG` menyorot digit sasaran & digit kanan) dan **Kaedah 2** (`renderRoundNumberLineSVG` memaparkan garis nombor `low – mid – high`).
  - Kertas Conteng 2 lapisan dengan templat kotak `Ratus | Puluh | Sa` + garis nombor kosong, Mod Cabaran 35s dengan `Semak Kesilapan`, dan Nota Konsep hukum digit kanan `0–4` vs `5–9`.
- **Item Berisiko / Semakan Manual di Pelayar:**
  - Semak kejelasan teks soalan KBAT (`inv1`–`inv6`) dalam kedua-dua bahasa `BM | EN` serta ketepatan titik merah pada garis nombor `renderRoundNumberLineSVG`.

### 3. `Kuiz/kuiz_tambah_tolak_tahun2.html` (Tambah & Tolak dalam Lingkungan 1 000)
- **Bahagian/Fungsi Lama Diganti/Dibuang:**
  - Kanvas tunggal lama `drawScratchTemplate()` + `initScratchpad()`, enjin lama `buildCalcDeck()`, `generateQuestion()`, `getDynamicSteps()`, `openWrongModal()`, `openTheoryModal()`, `applyLanguageUI()`, `setLang()`, `setMode()`, dan `showSummary()`.
- **Perkara Baharu Ditambah/Dibaiki:**
  - Enjin v4.0 penuh (`FULL_DECK` 26 kad unik meliputi tambah/tolak tanpa kumpul semula, kumpul semula, tolak merentas sifar seperti `500 − 236` dan `1 000 − 365`, serta 6 soalan anu & masalah harian).
  - Rajah bentuk lazim langkah demi langkah (`renderVerticalCalcSVG`) selari dengan *typewriter* untuk **Kaedah 1** + garis lompatan (`renderJumpLineM2SVG`) untuk **Kaedah 2**.
  - Kertas Conteng 2 lapisan (`templateCanvas` + `drawCanvas` dengan `destination-out`) dengan kotak bawa/pinjam kuning atas dan templat kosong untuk soalan anu (`blank_vertical`) supaya sifar kebocoran jawapan.
  - Nota Konsep bergambar menunjukkan contoh `368 + 257 = 625` dan `500 − 236 = 264` serta amaran pengiraan kanan ke kiri.
- **Item Berisiko / Semakan Manual di Pelayar:**
  - Semak kedudukan nombor pinjam di atas digit Ratus/Puluh/Sa (`renderVerticalCalcSVG`) bagi kes merentas sifar (`500 − 236`, `704 − 258`, `1000 − 365`) dan kesesuaian saiz petak Kertas Conteng 4 lajur pada telefon.

### 4. `Kuiz/kuiz_darab_bahagi_tahun2.html` (Darab & Bahagi Asas)
- **Bahagian/Fungsi Lama Diganti/Dibuang:**
  - Kanvas tunggal lama `drawScratchTemplate()` + `drawWrappedCanvasText()` + `initScratchpad()`, enjin lama `buildTopicDeck()`, `renderVisualStageHTML()`, `svgConceptStep()`, `openWrongModalForIndex()`, `openTheoryModal()`, `applyLanguageUI()`, `setLang()`, `setMode()`, dan `renderSummaryContent()`.
- **Perkara Baharu Ditambah/Dibaiki:**
  - Enjin v4.0 penuh (`FULL_DECK` 28 kad unik meliputi sifir `2–10`, hukum darab/bahagi dengan `0`, bahagi berbaki (`17 ÷ 3`, `23 ÷ 4`, `38 ÷ 6`), dan anu darab/bahagi).
  - Penapisan keutamaan Mod Cabaran (`challengePriority`): soalan sifir mudah `2`, `5`, dan `10` diberi `challengePriority: false` supaya dikurangkan dalam Mod Cabaran 35s.
  - Kertas Conteng 2 lapisan dengan kotak kumpulan besar (`mul` & `div`), Modal Pembetulan 2 Kaedah (**Kaedah 1** kumpulan/bakul pengongsian + **Kaedah 2** jadual sifir `1×–10×`), serta Nota Konsep bergambar dengan amaran hukum baki (`baki < pembahagi`).
- **Item Berisiko / Semakan Manual di Pelayar:**
  - Semak susunan 2 baris kotak kumpulan (`groups > 5`, contohnya `8` atau `9` kumpulan) dalam `renderGroupArraySVG` dan Kertas Conteng pada skrin telefon mudah alih, serta uji paparan pilihan `baki` dalam kedua-dua bahasa `BM | EN`.
