# Laporan Penyeragaman Kelompok 2 (Tahun 1) — Piawaian v4.0 (`docs/MASTERPLAN_V4.md`)

Semua 8 modul Matematik Tahun 1 telah diseragamkan kepada piawaian **v4.0** dengan tema **Biru Langit (`#0284c7`)**, latar polka-dot (`#7dd3fc`), pil skor kuning emas (`#f59e0b`), dwibahasa serentak **BM | EN**, Kertas Conteng **2 lapisan** (`templateCanvas` + `drawCanvas` dengan `destination-out`), Modal Pembetulan **2 Kaedah** berperingkat (4 langkah + *typewriter* + sorotan SVG + butang Jeda/Sambung/Ulang), Nota Konsep bergambar SVG khusus silibus Tahun 1, serta rekod telemetri `ds_attempts` (`duration_seconds` dan `topic_slug`).

---

## Ringkasan Semakan Struktur (PowerShell)

| Fail | `topic_slug` | Kad Unik | Baki Kurungan JS (`{`/`}`) | Tema `#0284c7` & `#f59e0b` | Kanvas 2 Lapisan | Enjin `Set()` + Fisher-Yates + Imbangan A/B/C/D | Guardrails (`DOMContentLoaded`, Timer Cleanup, `safeIndex`) |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `Kuiz/kuiz_nombor_tahun1.html` | `nombor-bulat-t1` | 28 | `346 / 346` | Lulus | Lulus | Lulus | Lulus |
| `Kuiz/kuiz_bundar_tahun1.html` | `bundar-puluh-t1` | 26 | `376 / 376` | Lulus | Lulus | Lulus | Lulus |
| `Kuiz/kuiz_operasi_tahun1.html` | `operasi-asas-t1` | 26 | `424 / 424` | Lulus | Lulus | Lulus | Lulus |
| `Kuiz/kuiz_pecahan_tahun1.html` | `pecahan-t1` | 26 | `419 / 419` | Lulus | Lulus | Lulus | Lulus |
| `Kuiz/kuiz_wang_tahun1.html` | `wang-t1` | 26 | `336 / 336` | Lulus | Lulus | Lulus | Lulus |
| `Kuiz/kuiz_masa_tahun1.html` | `masa-waktu-t1` | 26 | `348 / 348` | Lulus | Lulus | Lulus | Lulus |
| `Kuiz/kuiz_ukuran_tahun1.html` | `ukuran-t1` | 26 | `352 / 352` | Lulus | Lulus | Lulus | Lulus |
| `Kuiz/kuiz_bentuk_tahun1.html` | `bentuk-t1` | 26 | `427 / 427` | Lulus | Lulus | Lulus | Lulus |

---

## Perincian Mengikut Fail

### 1. `Kuiz/kuiz_nombor_tahun1.html` (`nombor-bulat-t1`)
- **Bahagian/Fungsi Lama Diganti/Dibuang:** `shuffle`, `numToWordsBM`, `numToWordsEN`, `renderBlocksSVG`, `pickNumber`, `buildUniqueOptions`, `generateQuestion`, `applyLanguageUI`, `setLang`, `setMode`, `renderProgress`, `handleAnswer`, `openWrongModal`, `skipTypewriter`, `toggleDeepTutorial`, `closeWrongModal`, `recordQuizAttempt`, `showSummary`, `switchFromSummary`, `openTheoryModal`, `closeTheoryModal`.
- **Perkara Baharu Ditambah/Dibaiki:** `FULL_DECK` 28 kad unik (blok asas-10 Puluh & Sa hingga 100, bacaan/tulisan angka, Nilai Tempat vs Nilai Digit, cerakinan, banding/susun, dan pola nombor), Mod Cabaran 35s dengan `challengePriority` & skrin `Semak Kesilapan`, Kertas Conteng 2 lapisan (`Puluh | Sa` & garis pola), Modal Pembetulan 2 Kaedah dengan `togglePauseModal`, Nota Konsep bergambar SVG (0–100 Tahun 1), dan trofi animasi `spring-pop`.
- **Item Semakan Manual:** Uji penukaran bahasa BM/EN semasa Modal Pembetulan dan Nota Konsep dibuka, serta semak lukisan garisan blok pada kanvas selepas perubahan saiz tetingkap.

### 2. `Kuiz/kuiz_bundar_tahun1.html` (`bundar-puluh-t1`)
- **Bahagian/Fungsi Lama Diganti/Dibuang:** `shuffle`, `renderNumberLineSVG`, `renderHighlightedDigitCard`, `pickNonMultipleOfTen`, `buildUniqueOptions`, `generateQuestion`, `applyLanguageUI`, `setLang`, `setMode`, `renderProgress`, `handleAnswer`, `openWrongModal`, `skipTypewriter`, `toggleDeepTutorial`, `closeWrongModal`, `recordQuizAttempt`, `showSummary`, `switchFromSummary`, `openTheoryModal`, `closeTheoryModal`.
- **Perkara Baharu Ditambah/Dibaiki:** `createCardDeck()` 26 kad unik khusus pembundaran **puluh terdekat (0–100)** (termasuk kes titik tengah `x5` dan `95–99 → 100`, soalan songsang/KBAT, dan masalah harian), rajah garis nombor tanpa kebocoran jawapan, Kertas Conteng 2 lapisan (templat garis nombor & kotak `Puluh | Sa`), Modal 2 Kaedah (`Garis Nombor` & `Tengok Digit Sa`), dan Nota Konsep dengan `AMARAN PENTING` yang di-bold/highlight.
- **Item Semakan Manual:** Semak visual lengkung lompatan garis nombor pada langkah 3 modal pembetulan dan ujian pemasa 35s dalam Mod Cabaran.

### 3. `Kuiz/kuiz_operasi_tahun1.html` (`operasi-asas-t1`)
- **Bahagian/Fungsi Lama Diganti/Dibuang:** Enjin contengan satu lapisan lama (`setupScratchpadEvents`, `getPos`, `startDraw`, `moveDraw`, `endDraw`, `resetScratchpadTemplate`, `setPenColor`, `setEraser`), serta fungsi kitaran kuiz lama (`shuffle`, `renderBentukLazim`, `renderEquationCard`, `buildUniqueOptions`, `generateQuestion`, `renderAnimatedStepSVG`, `startStepAnimationLoop`, `jumpToAnimStep`, `replayStepAnimation`, `applyLanguageUI`, `setLang`, `setMode`, `renderProgress`, `handleAnswer`, `openWrongModal`, `toggleDeepTutorial`, `closeWrongModal`, `recordQuizAttempt`, `showSummary`, `switchFromSummary`, `openTheoryModal`, `closeTheoryModal`).
- **Perkara Baharu Ditambah/Dibaiki:** 26 kad unik tambah & tolak **dalam lingkungan 100 sahaja** (tanpa & dengan kumpul semula, cari anu `[ ? ]`, dan penyelesaian masalah), naik taraf kanvas satu lapisan kepada **2 lapisan** (`templateCanvas` + `drawCanvas` + `destination-out`) dengan templat `Puluh | Sa` Bentuk Lazim, Modal 2 Kaedah (`Bentuk Lazim` dengan petunjuk pinjam/kumpul semula + `Cerakin & Lompat`), dan Nota Konsep bergambar contoh `28 + 16` serta `42 − 17`.
- **Item Semakan Manual:** Uji penggunaan Pemadam (`Eraser`) pada Kertas Conteng Mod Latihan untuk mengesahkan garis templat `Puluh | Sa` kekal utuh tanpa terpadam.

### 4. `Kuiz/kuiz_pecahan_tahun1.html` (`pecahan-t1`)
- **Bahagian/Fungsi Lama Diganti/Dibuang:** Terbitan baharu dalam format `.html` menggantikan struktur fail legasi `Kuiz/kuiz_pecahan_tahun1.htm` (`shuffle`, `renderFractionSVG`, `buildUniqueOptions`, `buildFractionDeck`, `generateQuestion`, `renderAnimatedStepSVG`, `startStepAnimationLoop`, `jumpToAnimStep`, `replayStepAnimation`, `applyLanguageUI`, `setLang`, `setMode`, `renderProgress`, `handleAnswer`, `openWrongModal`, `toggleDeepTutorial`, `closeWrongModal`, `recordQuizAttempt`, `showSummary`, `switchFromSummary`, `openTheoryModal`, `closeTheoryModal`).
- **Perkara Baharu Ditambah/Dibaiki:** 26 kad unik merangkumi **1/2 (setengah), 1/4 (suku), 2/4, 3/4**, konsep bahagian **sama besar** vs tidak sama besar (`P/Q/R/S`), bahagian tidak berlorek, kesetaraan `2/4 = 1/2`, istilah pecahan, dan soalan harian; bendera `requiresDiagram: true` pada soalan rajah supaya kekal dipaparkan dalam Mod Cabaran; Kertas Conteng 2 lapisan (bulatan & jalur 4 bahagian); Modal 2 Kaedah & Nota Konsep khusus Tahun 1.
- **Item Semakan Manual / Risiko:** Fail legasi `Kuiz/kuiz_pecahan_tahun1.htm` masih wujud di dalam folder `Kuiz/` sebagai fail asal — tiada pautan sedia ada merujuknya, namun boleh dipadam secara manual selepas fail `.html` baharu disahkan.

### 5. `Kuiz/kuiz_wang_tahun1.html` (`wang-t1`)
- **Bahagian/Fungsi Lama Diganti/Dibuang:** `shuffle`, `buildMoneyPools`, `renderCoinSVG`, `renderNoteSVG`, `buildUniqueOptions`, `generateQuestion`, `renderAnimatedStepSVG`, `startStepAnimationLoop`, `jumpToAnimStep`, `replayStepAnimation`, `applyLanguageUI`, `setLang`, `setMode`, `renderProgress`, `handleAnswer`, `openWrongModal`, `toggleDeepTutorial`, `closeWrongModal`, `recordQuizAttempt`, `showSummary`, `switchFromSummary`, `openTheoryModal`, `closeTheoryModal`.
- **Perkara Baharu Ditambah/Dibaiki:** 26 kad unik khusus wang Tahun 1 (**syiling 5, 10, 20, 50 sen** dan **wang kertas RM1, RM5, RM10** sahaja; tukaran `100 sen = RM1`; tambah/tolak wang dan baki pembelian), `requiresDiagram: true` pada kad pengiraan syiling/wang kertas tanpa bocor jumlah, Kertas Conteng 2 lapisan bertemplat `RM | sen`, Modal 2 Kaedah (`Susun Terbesar` & `Gabung Nilai Mudah` / `Bentuk Lazim Wang`), serta Nota Konsep bergambar SVG.
- **Item Semakan Manual:** Pastikan susunan syiling/wang kertas dalam kotak SVG tidak bertindih pada skrin telefon bimbit bersaiz sempit (`360px`).

### 6. `Kuiz/kuiz_masa_tahun1.html` (`masa-waktu-t1`)
- **Bahagian/Fungsi Lama Diganti/Dibuang:** `shuffle`, `buildCalendarAndActivityPool`, `renderAnalogClockSVG`, `buildUniqueOptions`, `pickUniqueHour`, `generateQuestion`, `renderAnimatedStepSVG`, `startStepAnimationLoop`, `jumpToAnimStep`, `replayStepAnimation`, `applyLanguageUI`, `setLang`, `setMode`, `renderProgress`, `handleAnswer`, `openWrongModal`, `toggleDeepTutorial`, `closeWrongModal`, `recordQuizAttempt`, `showSummary`.
- **Perkara Baharu Ditambah/Dibaiki:** 26 kad unik khusus masa Tahun 1 (muka jam analog **tepat**, **setengah jam**, **suku jam** dengan `requiresDiagram: true`, waktu dalam sehari, 7 hari seminggu, dan 12 bulan setahun), Kertas Conteng 2 lapisan bertemplat muka jam kosong (`12, 3, 6, 9`), Modal 2 Kaedah (`Jarum Pendek & Panjang` + `Pecahan Muka Jam`), dan Nota Konsep bergambar jam `4:15` & `7:30`.
- **Item Semakan Manual:** Semak kejelasan kedudukan jarum pendek yang berada di tengah antara dua nombor bagi soalan setengah jam (contoh `1:30`, `4:30`, `11:30`).

### 7. `Kuiz/kuiz_ukuran_tahun1.html` (`ukuran-t1`)
- **Bahagian/Fungsi Lama Diganti/Dibuang:** `shuffle`, `buildUniqueOptions`, `svgLengthCompare`, `svgPaperClips`, `svgBalanceScale`, `svgWaterBeakers`, `buildMeasureDeck`, `generateQuestion`, `renderAnimatedStepSVG`, `startStepAnimationLoop`, `jumpToAnimStep`, `replayStepAnimation`, `applyLanguageUI`, `setLang`, `setMode`, `renderProgress`, `handleAnswer`, `openWrongModal`, `toggleDeepTutorial`, `closeWrongModal`, `recordQuizAttempt`, `showSummary`, `switchFromSummary`, `openTheoryModal`, `closeTheoryModal`.
- **Perkara Baharu Ditambah/Dibaiki:** 26 kad unik khusus silibus Tahun 1 menggunakan **unit bukan piawai dan perbandingan terus sahaja** (klip kertas, jengkal, dacing berat/ringan/seimbang, guli, bekas penuh/separuh/kosong, dan cawan — tiada `cm/m/g/kg/ml/l`), `requiresDiagram: true` pada soalan rajah ukuran, Kertas Conteng 2 lapisan bertemplat `Garis Mula` & petak unit, Modal 2 Kaedah, dan Nota Konsep bergambar.
- **Item Semakan Manual:** Semak bilangan guli dalam bekas neraca pada kad 6 & 8 biji guli supaya setiap nombor langkah pembetulan mudah dibaca di pelayar.

### 8. `Kuiz/kuiz_bentuk_tahun1.html` (`bentuk-t1`)
- **Bahagian/Fungsi Lama Diganti/Dibuang:** `shuffle`, `buildUniqueOptions`, `buildShapeDeck`, `generateQuestion`, `renderAnimatedStepSVG`, `startStepAnimationLoop`, `jumpToAnimStep`, `replayStepAnimation`, `applyLanguageUI`, `setLang`, `setMode`, `renderProgress`, `handleAnswer`, `openWrongModal`, `toggleDeepTutorial`, `closeWrongModal`, `recordQuizAttempt`, `showSummary`, `switchFromSummary`, `openTheoryModal`, `closeTheoryModal`.
- **Perkara Baharu Ditambah/Dibaiki:** 26 kad unik khusus Tahun 1 merangkumi **6 bentuk 3D** (`Kubus, Kuboid, Piramid, Kon, Silinder, Sfera`), objek harian & sifat bergolek/rata, **4 bentuk 2D** (`Segi empat sama, Segi empat tepat, Segi tiga, Bulatan`), bilangan sisi/bucu, serta pola bentuk 2D & 3D (`requiresDiagram: true`), Kertas Conteng 2 lapisan bertemplat 4 petak bentuk/pola, Modal 2 Kaedah, dan Nota Konsep bergambar 3D & 2D.
- **Item Semakan Manual:** Semak rendering jalur pola 3D (`svgPatternRow` dengan `scale(0.55)`) bagi memastikan semua ikon 3D kekal jelas dan tidak terpotong di tepi skrin mudah alih.
