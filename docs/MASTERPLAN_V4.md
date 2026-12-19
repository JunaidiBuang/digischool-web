# MASTERPLAN INDUK & SPESIFIKASI TEKNIKAL (v4.2)
**DigiSchool.my — Sekolah Digital Interaktif (KSSR, KSSM, Peperiksaan & KAFA)**
*Single Source of Truth • Override v1.0, v2.0, v3.0, v4.0 & v4.1*

---

## 0. Aliran Kerja Pembangunan (Developer Workflow)
- **Rujukan Kod Struktur Terkini (Skema Utama):** Gunakan `Kuiz/kuiz_pecahan_tahun3.html` sebagai **model skema dan templat rujukan utama terbaharu** untuk semua pembinaan modul baharu selepas ini *(mengatasi templat terdahulu seperti `kuiz_wang_tahun2.html`, `kuiz_ukuran_tahun2.html`, `kuiz_tambah_tolak_tahun3.html`, dan `kuiz_darab_bahagi_tahun3.html` yang kekal sebagai rujukan kes khusus pengiraan bertulis/ukuran)*.
- **Mod Penghantaran Tanpa Pra-Lihat Automatik:** Jangan jalankan atau buka *live browser preview* / subagen pelayar secara automatik kecuali diminta secara khusus oleh pengguna.
- **Prinsip Pengemaskinian Dokumentasi:** Elakkan menampal blok kod *boilerplate* yang panjang berulang-ulang; nyatakan dengan jelas bahagian enjin asas yang kekal (disalin daripada fail rujukan) dan bahagian yang berubah mengikut bab.
- **Pengesahan Selepas Suntingan:** Selepas fail dicipta atau dikemas kini, nyatakan nama fail serta ringkasan perubahan ringkas supaya pengguna boleh menyemak terus fail di folder dan membuka fail `.html` secara manual di pelayar.

---

## 1. Seni Bina SaaS, PWA & Infrastruktur
- **Domain Rasmi & Infrastruktur:**
  - Domain: `https://digischool.my`
  - Hosting: **Vercel** • Repositori: GitHub `digischool-web` • Backend / Auth / DB: **Supabase**.
  - **Auto-Backup Terjadual (10:00 AM & 10:00 PM):** Skrip `scripts/auto_backup_10am_10pm.ps1` (rujuk `docs/PANDUAN_AUTO_BACKUP_GDRIVE_GITHUB.md`) menjalankan sandaran sehala (`robocopy /MIR`) ke `G:\My Drive\DigiSchool_Backup\digischool_web` dan sandaran GitHub (`git status`/`add`/`commit`/`push`), serta merekod status ke `logs/auto_backup.log` & `logs/last_status.txt`.
- **Struktur Fail Statik PWA:**
  - `index.html` — Halaman Utama (*Landing Page* + Kalkulator Harga Telus + Kod Promo Alumni).
  - `dashboard.html` — Lobi Sekolah (*Student Dashboard* + Penukar Profil Anak + Kredit Percuma/Pro).
  - `manifest.json` & `sw.js` — Sokongan pemasangan aplikasi skrin utama (*Add to Home Screen*).
  - `Kuiz/*.html` — Modul kuiz Sekolah Rendah (Tahun 1–3) dibina sebagai **Single-File Self-Contained HTML** dengan pautan balik ke `../dashboard.html` serta penyimpanan rekod ke `localStorage` (`ds_attempts`, termasuk `duration_seconds`) dan Supabase (`quiz_attempts`).
  - `quiz-engine-sr.html` + `data-sr/*.json` — Modul kuiz Sekolah Rendah (Tahun 4–6) menggunakan seni bina **Enjin + JSON** (`quiz-engine-sr.html` membaca `data-sr/*.json`), dengan alat semakan `scripts/verify-sr-json.js`.
  - `quiz-engine-sm.html` + `data-sm/*.json` — Modul kuiz Sekolah Menengah (KSSM) menggunakan seni bina **Enjin + JSON** (enjin berpusat `quiz-engine-sm.html` membaca fail data berasingan `data-sm/*.json`), dengan alat semakan `semak-sm.html` dan `scripts/verify-sm-json.js`.
- **Aliran Autentikasi & Profil Telefon (Web Utama):**
  - Pengguna log masuk atau mendaftar akaun menggunakan **emel terlebih dahulu**.
  - Selepas berjaya log masuk/daftar, sistem menyemak profil pengguna dan **meminta nombor telefon / WhatsApp (jika belum lengkap)** sebelum atau semasa meneruskan akses penuh ke lobi sekolah (`dashboard.html`) dan modul kuiz.
- **Model Langganan, Pro-Rate & Kawalan Akses:**
  - **Akaun Percuma:** 3 kredit set soalan percuma (rekod topik dibuka disimpan dalam `unlocked_topics` supaya ulang kaji tidak menolak kredit tambahan), had **1 nombor WhatsApp unik**.
  - **Pelan Pro & Caj FPX:** **RM5/bulan**, **RM28/6 bulan**, **RM50/tahun** + caj transaksi FPX **RM1.00** melalui **CHIP / Billplz**.
  - **Profil Anak Tambahan & Kiraan Pro-Rate:** Kadar asas anak tambahan ialah **+RM3.50/bulan**, **+RM19.50/6 bulan**, atau **+RM35.00/tahun** dengan **kiraan pro-rate** mengikut baki tempoh langganan akaun induk yang sedang aktif.
  - **Kawalan 1-Peranti Aktif:** `active_session_token` disemak semasa mula kuiz dan semasa penghantaran markah untuk mengelakkan perkongsian sesi serentak.
- **Ciri WhatsApp & Sistem Ganjaran Top 10 Bulanan:**
  - **Butang Kongsi Keputusan Tamat Kuiz (`wa.me` — Percuma / Semua Akaun):** Tindakan perkongsian terus secara manual melalui pautan `wa.me` daripada peranti murid/ibu bapa sendiri tanpa sebarang kos mesej API pelayan; wajib diletakkan pada **kedua-dua Mod Latihan dan Mod Cabaran** (sebagaimana piawaian rujukan Tahun 2 / Darjah 2 dan modul v4.0).
  - **Laporan Prestasi WhatsApp Hujung Bulan Automatik (Eksklusif Pro — Pelayan/API):** Ringkasan pencapaian bulanan murid yang dijana dan dihantar secara automatik melalui integrasi pelayan/API WhatsApp terus kepada ibu bapa akaun Pro pada setiap hujung bulan.
  - **Leaderboard Top 10 Bulanan:**
    - Sekatan kemenangan: **Maksimum 1 kali setiap 3 bulan** bagi setiap pemenang supaya peluang hadiah diagihkan secara adil.
    - Susunan prioriti penentu kedudukan (*tie-breaker*): **(1) paling banyak soalan dijawab → (2) paling banyak jawapan betul → (3) jumlah masa terpantas (`duration_seconds`)**.

---

## 2. Identiti Visual & Kod Warna Mengikut Tahun
- **Tipografi & Gaya:** Fon Google (`Quicksand` / `Plus Jakarta Sans` + `Fredoka`), latar belakang bertekstur polka-dot (`radial-gradient`), kad putih berpenjuru bulat (`border-radius: 24px`), pil skor kuning emas (`#f59e0b` / `#facc15`), sepanduk mesra kanak-kanak (*"Jom Belajar..."*).
- **Kod Warna Tahap:**
  - **Tahun 1 (KSSR Semakan):** Biru Langit (`#0284c7`)
  - **Tahun 2 (KSSR Semakan):** Hijau Zamrud (`#059669`)
  - **Tahun 3 (KSSR Semakan):** Ungu Violet Ceria (`#7c3aed`)
  - **Tahun 4 – Tahun 6:** Warna ceria berbeza setiap tahun
  - **Tingkatan 1 – Tingkatan 5 (KSSM):** Tema Bersih / Fokus Peperiksaan

---

## 3. Piawaian Modul *Single-File Self-Contained HTML* (Kekal vs Berubah)

### A. Bahagian Kekal / Salin daripada Model Skema Terbaharu (`Kuiz/kuiz_pecahan_tahun3.html`)
Bahagian rangka dan enjin teras ini dikekalkan seragam merentas semua modul tanpa menulis semula logik asas:
1. **Rangka Single-File, Tema & Pil Skor:** Struktur HTML/CSS kendiri, pautan balik `../dashboard.html`, kod warna tahun, serta pil skor kuning emas (`⭐ Skor: X / 20 • Soalan Nombor Y` / `⭐ Score: X / 20 • Question Y`).
2. **Dwibahasa Serentak (`BM | EN`):** Fungsi `setLanguage()` dan `updateStaticUIText()` yang menukar bahasa UI, soalan, pilihan, label dalam SVG, Nota Konsep, Kertas Conteng, Modal Pembetulan, dan skrin tamat serta-merta tanpa memuat semula halaman.
3. **Enjin Kitaran 20 Soalan, Variasi Kad & Pengimbangan Pilihan (Minimum `24–30+` Kad/Senario Unik):**
   - Setiap modul wajib menyediakan **minimum 24–30+ kad/senario unik** menggunakan gabungan **penjana parameter dinamik** (bagi topik berparameter luas seperti nombor, operasi, wang, dan ukuran) dan **variasi terkawal** (bagi topik bervisual atau skop silibus spesifik), kemudian dikocok menggunakan `fisherYatesShuffle()` bagi membentuk sesi 20 soalan unik.
   - `buildUniqueOptions()` menggunakan `Set()` untuk menjamin tepat 4 pilihan unik (A, B, C, D) dengan 1 jawapan betul, serta memastikan **pilihan distraktor (`Set()`) dan langkah pembetulan 2 kaedah sentiasa selari dengan nilai soalan yang dijana**.
   - Pengimbang kedudukan `prevCorrectPositions` supaya huruf jawapan betul tidak berada pada huruf yang sama melebihi **2 soalan berturut-turut** (`prev1 === prev2`).
4. **Mod Latihan Berpandu vs Mod Cabaran (35s), Semak Kesilapan & Skrin Tamat:**
   - **Mod Latihan Berpandu:** Tanpa pemasa; sertakan **petunjuk/clue ringkas yang mesra murid dan jelas** (`#practiceClueBox`) pada soalan. Apabila jawapan salah, paparkan jawapan tepat beserta butang **`🔍 Lihat Jalan Kira 2 Kaedah`** (`🔍 View 2-Method Solution`) dalam `#feedbackBanner` supaya murid boleh membuka semula tutorial pada bila-bila masa, selain membuka Modal Pembetulan 2 Kaedah.
   - **Mod Cabaran (35s):** Pemasa **35 saat/soalan**, pemberat soalan mudah dikurangkan (`challengePriority`), Nota Konsep dikunci (`🔒`), dan mengekalkan tahap ujian tanpa petunjuk/bantuan penuh.
   - **Semakan Kesilapan & Kongsi WhatsApp untuk Kedua-dua Mod:** Kedua-dua Mod Latihan dan Mod Cabaran menyediakan senarai **Semak Kesilapan** (`#reviewMistakesBox`) pada skrin keputusan akhir (memaparkan nombor & teks soalan, `Jawapan kamu: ... • Tepat: ...`, serta butang **`💡 2 Kaedah →`** untuk membuka semula tutorial langkah demi langkah) supaya murid dapat bermuhasabah kelemahan mereka selepas tamat sesi. Butang **Kongsi ke WhatsApp (`wa.me`)** juga wajib tersedia pada skrin keputusan untuk **kedua-dua Mod Latihan dan Mod Cabaran** *(berbeza daripada Laporan Prestasi WhatsApp Hujung Bulan automatik yang eksklusif untuk akaun Pro)*.
   - **Skrin Tamat & Telemetri:** Animasi pop-up ganjaran/trofi (`spring-pop` untuk skor $\ge 16/20$ + lencana bonus laju jika layak), serta rakaman ke `localStorage` (`ds_attempts`, termasuk `duration_seconds`, `topic_slug`, `grade_level`, `mode`, `score`) dan Supabase (`quiz_attempts`).
5. **Susunan DOM Utama & Kertas Conteng 2 Lapisan Boleh Skrol (Piawaian Rasmi Pengiraan Bertulis):**
   - Turutan wajib `#quizSection`: **`#visualContainer` → `#optionsGrid` → `#feedbackBanner` → `#scratchpadDrawer`**.
   - **Kertas Conteng Boleh Skrol ke Bawah (`Scrollable Tall Canvas Viewport`):** Piawaian rasmi mulai sekarang untuk semua modul pengiraan bertulis (terutama bahagi panjang dan operasi bertingkat) — bar alat contengan (warna pen, pemadam `destination-out`, padam contengan) kekal tetap di bahagian atas `#scratchpadDrawer`; kedua-dua lapisan `<canvas id="templateCanvas">` (`pointer-events: none`) dan `<canvas id="drawCanvas">` lutsinar dibalut dalam bekas viewport boleh skrol menegak (`height: 260–300px; overflow-y: auto`) dengan ketinggian kanvas dalaman lebih panjang (`620–680px`) serta jalur skrol sentuh tepi (`touch-action: pan-y`) dan butang lompat `↑ Atas` / `↓ Bawah`; pengiraan koordinat lukisan menggunakan `clientX/clientY` ditolak `getBoundingClientRect()` kanvas, saiz kanvas DPR diset secara responsif selepas laci dibuka dengan pengekalan dakwat semasa `resize` / buka semula laci, dan grid kosong sahaja dalam Mod Cabaran.
6. **Pembersihan Pemasa:** `clearChallengeTimer()` dan `clearAllModalTimers()` (`clearInterval`/`clearTimeout`) dijalankan pada awal setiap penukaran soalan, mod, langkah modal, atau penutupan modal.
7. **Gaya Huruf *Cursive* bagi Unit Liter (`l` & `ml`):** Setiap kali simbol `l` (liter / litre) atau `ml` (mililiter / millilitre) muncul di seluruh modul kuiz — merangkumi teks soalan, pilihan jawapan, petunjuk/*clue*, Kertas Conteng, Nota Konsep, Modal Pembetulan (termasuk *typewriter*), serta label rajah `<svg>` — huruf kecil `l` **wajib** menggunakan gaya *cursive* (`.lit-cursive` pada HTML melalui `formatLitreHTML()` / `formatLitreRichHTML()` dengan fon kursif/skrip yang jelas seperti `'Brush Script MT', 'Segoe Script', 'Dancing Script', 'Comic Sans MS', cursive`, dan `<tspan class="lit-cursive">` pada SVG melalui `litSvg()`) supaya tidak keliru dengan nombor `1`. Unit liter dijelaskan sebagai `l (liter)` (BM) dan `l (litre)` (EN).

### B. Bahagian Berubah Mengikut Bab
Bahagian ini disesuaikan khusus mengikut silibus dan objektif pembelajaran setiap modul:
1. **Bank Soalan Unik & Strategi Variasi (Minimum `24–30+` Kad/Senario):** Gabungan **penjana parameter dinamik** (topik berparameter luas: nombor, operasi, wang, ukuran) dan **variasi terkawal** (topik bervisual/silibus spesifik), dikocok dengan `fisherYatesShuffle()`, meliputi variasi *pool* dan kes silibus bab (termasuk soalan berayat harian dan cari nilai anu `[ ? ]` tanpa membocorkan hasil pertengahan atau jawapan songsangan), dengan distraktor `Set()` yang sepadan dengan nilai terhasil.
2. **Rajah & Animasi SVG Bab:** Penjana SVG khusus bab (*Zero Answer-Leak*: tidak memaparkan jawapan terus, label jawapan dalam kurungan, atau rumus terus pada kad soalan).
3. **Templat Awal Kertas Conteng Bab (Bahasa Mesra Murid):** Susunan kotak/lajur/jalur/garis panduan pada `templateCanvas` dalam Mod Latihan yang membantu murid merangka kiraan tanpa membocorkan jawapan (dan bertukar kepada grid kosong dalam Mod Cabaran). **Penting:** Pada teks antara muka dan arahan Kertas Conteng yang dibaca murid, **jangan guna frasa teknikal** seperti *"tanpa bocor jawapan"*; tulis arahan yang natural dan jelas untuk kanak-kanak.
4. **Nota Konsep Bergambar SVG Lengkap Silibus (`📖 Nota Konsep`):** Wajib menyertakan ringkasan rumus/perkaitan serta **contoh bergambar rajah SVG untuk semua subtopik utama bab tersebut mengikut skop silibus tahap masing-masing** *(contohnya bagi Pecahan Tahun 3: pecahan wajar, pecahan tak wajar, pecahan setara, bentuk termudah, serta tambah/tolak penyebut sama sahaja — tanpa menyamakan penyebut berbeza; bagi Perpuluhan & Peratus: sertakan kotak **Petua** `BM | EN` dengan contoh menukar `1/100` kepada `0.01` menerangkan 2 sifar pada `100` dan pergerakan titik 2 tempat ke kiri, pasangan pendaraban ke penyebut 100 seperti `2 × 50 = 100`, `4 × 25 = 100`, `10 × 10 = 100`, serta pergerakan titik `× 100` / `÷ 100`)*, berserta amaran penting yang di-*bold* dan di-*highlight*.
5. **Modal Pembetulan 2 Kaedah (4 Langkah Konsep / `4–6` Langkah Dinamik Bentuk Lazim):**
   - **Kaedah 1** (Visual Konkrit / Bentuk Lazim berperingkat dengan sorotan SVG selari mengikut bilangan lajur nilai tempat operasi + 1 langkah pengesahan akhir hijau, iaitu `4–6` langkah bagi Bentuk Lazim berbilang digit) & **Kaedah 2** (Garis Nombor / Sifir / Faktor Sepunya / Cerakinan / Model Bar / Semakan Songsangan / Pembina Nilai Tempat).
   - **Perincian Langkah Perpuluhan, Perseratus & Tukaran Peratus:** Tutorial perpuluhan/perseratus tidak boleh melompat terus kepada jawapan akhir — terangkan dahulu bilangan petak perseratus serta sebab tiada baris penuh `10` (kerana `10` petak = `1` persepuluh) apabila `< 10`, diikuti langkah meletakkan titik perpuluhan dan mengisi nilai tempat (`Sa`, `Persepuluh`, `Perseratus`) secara berperingkat; bagi tukaran pecahan kepada peratus (seperti `3/4`), nyatakan pasangan pendaraban ke penyebut `100` secara terang (`4 × 25 = 100` serta pengangka didarab dengan `25` supaya nilai kekal setara).
   - *Typewriter* langkah demi langkah selaras dengan sorotan SVG tanpa teks bertindih, butang **⏸ Jeda / ▶ Sambung**, **↻ Ulang Langkah**, **↻ Ulang Animasi**, dan berhenti pada langkah terakhir. Apabila modal ditutup, kekal pada soalan semasa supaya murid menekan butang **`Soalan Seterusnya →`** secara manual.
   - **Keselarasan Nilai & Konteks Soalan Asal serta Jawapan Dipilih:** Pastikan semua nilai langkah pengiraan dan sorotan SVG bagi kedua-dua kaedah **sentiasa selari dengan nilai soalan yang dijana** (termasuk kad berparameter dinamik). Wajib masukkan semula teks/konteks soalan asal serta paparkan secara jelas **`Jawapan dipilih: [jawapan yang diklik murid]`** (`Selected answer`) di dalam modal pembetulan supaya murid sentiasa nampak konteks penuh dan kesilapan sendiri ketika meneliti langkah penyelesaian.

---

### C. Piawaian Sekolah Menengah (`quiz-engine-sm.html` + `data-sm/*.json`)
1. **Pemisahan Enjin & Data serta Alat Semakan:**
   - Asingkan logik enjin (`quiz-engine-sm.html`) daripada fail data modul (`data-sm/*.json`).
   - Setiap modul JSON wajib melalui semakan struktur dan kualiti menggunakan `scripts/verify-sm-json.js` dan `semak-sm.html` sebelum disahkan siap, dan modul baharu yang diuruskan secara eksplisit didaftarkan dalam senarai `KNOWN_MODULES` di `semak-sm.html`.
2. **Titik Mula Soalan & Bimbingan Berperingkat (*Baby Step*):**
   - Paparan panduan awal Mod Latihan dan Kertas Conteng wajib menggunakan format `PERSAMAAN / SOALAN ASAL` + `LANGKAH AWAL (SEBELUM MENGIRA)` + `RUANG JALAN KIRA` daripada persamaan/soalan asal tanpa sebarang langkah pengiraan pertengahan, kesimpulan magnitud, petua rumusan, atau separa jawapan pada kad visual/pengenalan soalan (`svg`), `scratchEquation`, atau `practiceGuide`.
3. **Kebersihan Sempadan, Teks Murid & Gaya Liter (`l` / `ml`):**
   - Pastikan tiada teks, formula, lencana, atau rajah/kotak SVG melimpah keluar (`overflow`) atau bertindih.
   - Dilarang meletakkan `\n` mentah dalam string yang dirender sebagai teks sebaris tanpa pemecahan baris sebenar (termasuk dalam teks nota, petua, pilihan, dan langkah tutorial).
   - Jangan paparkan maklumat mekanisme dalaman kepada murid (seperti notis `file://` atau data contoh terbina dalam), jangan dedahkan ID teknikal/kod soalan atau teks pintasan papan kekunci, dan jangan guna frasa teknikal seperti *"tanpa bocor jawapan"* pada teks arahan yang dibaca murid.
   - Kekalkan gaya huruf *cursive* bagi simbol singkatan unit liter (`l` & `ml`, melalui `.lit-cursive` / `<tspan class="lit-cursive">`) supaya tidak keliru dengan nombor `1`.
4. **Strategi Modul *Baby Step*, *Expandable Set* & Penapisan Mod Cabaran:**
   - Pecahkan topik bercabang atau mudah keliru kepada modul *baby step* (contohnya Bab 1A/1B, Bab 2A/2B, Bab 3A/3B, Bab 6A/6B, Bab 8A/8B, Bab 9A/9B, Bab 10A/10B), manakala topik berangkai/fokus dikekalkan sebagai modul berperingkat.
   - Gabungkan bank kad unik (`questions[]`, disyorkan sekurang-kurangnya 30 kad unik) dengan penjana variasi (`generators[]`) serta susun kunci `params` mengikut urutan kebergantungan (`Object.keys`) supaya butang `↻ Jana Semula` menghasilkan set soalan yang boleh berkembang tanpa ulangan ketara atau ralat kebergantungan.
   - Enjin menyusun sesi melalui `fisherYatesShuffle()`, `buildUniqueOptions()` (`Set()`), pengimbang `prevCorrectPositions` (maksimum 2 kali berturut-turut pada huruf sama), dan `DOMContentLoaded`.
   - Item yang dikhaskan untuk ujian lanjutan (seperti soalan perpuluhan dalam Bab 4) wajib bertanda `mode: "challenge"` / `challengeOnly: true` dan ditapis oleh `quiz-engine-sm.html` supaya **hanya muncul dalam Mod Cabaran** dan tidak muncul dalam Mod Latihan.
5. **Piawaian `notaKonsep` (`meta.notes`) & Tutorial 2 Kaedah Bertangga (`methods.m1` & `methods.m2`):**
   - `meta.notes` wajib menerangkan istilah/jargon dalam bahasa mudah difahami, menyertakan contoh konkrit bagi setiap kad/poin, analogi atau aplikasi harian, petua ingatan ringkas (seperti **KUTB** untuk tertib operasi), serta susunan rajah/kotak SVG yang kemas tanpa melimpah keluar (`overflow`) atau bertindih. Setiap istilah, format jawapan (seperti *pemfaktoran perdana berindeks*), atau simbol/tanda kurung penanda (seperti `[2]`) yang diuji dalam soalan wajib diterangkan maksudnya secara eksplisit dalam `notes` modul tersebut.
   - Setiap langkah dalam `methods.m1` dan `methods.m2` wajib menunjukkan asal-usul nombor dan operasi daripada langkah sebelumnya (**sekurang-kurangnya 4 langkah *baby step* berperingkat**, tiada nilai "muncul tiba-tiba" atau lompatan terus ke hasil akhir, dan tanpa mendedahkan jawapan akhir pada langkah awal), lengkap dengan kapsyen mengikut bahasa aktif (`BM`/`EN`) serta koordinat sorotan kotak SVG yang tepat.

---

## 4. Piawaian Pedagogi Buku Teks, Petunjuk (*Clue*), Had Langkah & Algoritma Bentuk Lazim (v4.2)
1. **Kaedah 1 (`methods.m1`) Wajib Kaedah Teras Buku Teks / Bentuk Lazim:** Bagi semua modul operasi nombor (Sekolah Rendah dan pengiraan asas Sekolah Menengah), `methods.m1` wajib menggunakan **Bentuk Lazim** yang terpakai secara konsisten untuk semua nombor. Helah congak atau strategi alternatif hanya dibenarkan pada `methods.m2` (maksimum 1 kaedah alternatif; dilarang meletakkan dua kaedah congak serentak).
2. **Hapus Had "Tepat 4 Langkah" bagi Bentuk Lazim Berbilang Digit:**
   - Kekalkan **4 langkah** sebagai piawaian bagi topik algebra, geometri, atau konsep bukan pengiraan bertingkat.
   - Bagi **Bentuk Lazim berbilang digit** (terutamanya bahagi panjang 4–5 digit dan darab 2 digit), **WAJIB gunakan bilangan langkah dinamik (`4` hingga `6` langkah)** mengikut bilangan lajur nilai tempat operasi + 1 langkah pengesahan akhir (hijau).
   - **DILARANG KERAS** memampatkan dua lajur nilai tempat (contohnya Puluh & Sa sekaligus seperti `72 ÷ 6 = 12`) ke dalam satu langkah semata-mata untuk memaksa had 4 langkah.
3. **Algoritma Bentuk Lazim KSSR Sebenar (Digit demi Digit — Haramkan Tolak Blok):**
   - **Bahagi Panjang:** Wajib mengikut algoritma buku teks KSSR Semakan secara ketat — proses **dari kiri ke kanan, turun 1 digit demi 1 digit** pada setiap langkah:
     * **DILARANG** guna kaedah tolak blok nilai penuh seperti `30 072 − 30 000 = 72`. Wajib tulis hasil darab separa sejajar tepat di bawah digit yang sedang dibahagi sahaja (contohnya `− 30` tepat di bawah `30`).
     * **Wajib paparkan langkah Sifar Tengah (`0 ÷ pembahagi = 0`)** secara eksplisit apabila digit yang diturunkan lebih kecil daripada pembahagi (contohnya `0` pada lajur Ratus bagi `30 072 ÷ 6`) supaya murid melihat asal-usul digit `0` pada hasil bahagi `5 012`.
   - **Tambah, Tolak & Darab:** Wajib bergerak **dari kanan ke kiri** (`Sa → Puluh → Ratus → Ribu → Puluh Ribu`), satu lajur demi satu lajur (atau pecahan lajur yang sejajar), lengkap dengan tanda `+1` bawa atas atau coretan pinjam tepat pada lajur berkenaan.
4. **Larangan Label KBAT Palsu:** Tajuk seperti `STRATEGI KBAT` atau `KBAT` dilarang pada soalan pengiraan rutin; label tersebut hanya dibenarkan untuk soalan penyelesaian masalah harian bukan rutin atau menaakul mengikut DSKP & buku teks KSSR/KSSM.
5. **Polisi Petunjuk (*Clue*) Lurus & Sifar Kebocoran:** Petunjuk Mod Latihan mesti ringkas, lurus, dan membimbing langkah mula mengikut buku teks. Dilarang menulis petunjuk *hipster* (helah pecah nombor pelik yang tidak praktikal untuk semua kes) dan dilarang membocorkan penukaran operasi atau persamaan separa siap (seperti `= 600 × 4`).

---

## 5. Piawaian Kotak SVG Besar, Grid Lajur Monospace Tetap & Visual *Typewriter* (v4.2)
1. **Asingkan Templat Visual Mengikut Sifat Topik:** Dilarang memaksa topik pengiraan bertingkat atau rajah kompleks menggunakan kotak teks mendatar kecil `440×162` gaya algebra asas.
2. **Grid Lajur Monospace Tetap (Anti-Melayang & Anti-Lompat):**
   - Bagi **SEMUA** rajah Bentuk Lazim (`+`, `−`, `×`, `÷`), setiap digit **WAJIB** dipetakan pada **Grid Lajur Tetap** menggunakan fon monospace (`JetBrains Mono`) dengan **1 koordinat `x` tetap bagi setiap lajur nilai tempat** (jarak seragam tetap `Δx`, contohnya `18px–22px` antara pusat lajur) yang **TIDAK BERUBAH dari Langkah 1 hingga Langkah terakhir**.
   - **Peraturan Penjajaran Ketat:**
     * Setiap digit pada nombor asal, hasil bahagi di atas bumbung, hasil tolak separa, baki, dan digit bawa atas/pinjam **WAJIB** menggunakan `x` lajur masing-masing (contohnya dalam `30 072 ÷ 6`, digit `5` pada Langkah 1 WAJIB duduk tepat pada koordinat `x` lajur ke-2 di atas angka `0` pertama — kekal di kedudukan piksel yang sama hingga `5 012` lengkap).
     * **DILARANG KERAS** menggunakan satu elemen `<text text-anchor="middle">` berpusat untuk hasil bahagi separa (yang menyebabkan digit `5` melayang ke kiri pada Langkah 1 lalu melompat ke kanan pada Langkah akhir).
3. **Spesifikasi Kotak SVG Besar (`viewBox="0 0 440 220"` hingga `280`, responsif `width:100%;max-width:440px;height:auto;`):** Wajib digunakan apabila rajah memerlukan susunan menegak atau bertingkat supaya rumah bahagi bertingkat ke bawah muat sepenuhnya, lega, tiada `overflow`, dan tiada teks bertindih:
   - **Sekolah Rendah (SR):** Bentuk Lazim menegak (`+`, `−`, `×` dengan lajur nilai tempat berjajar kanan, `+1` bawa atas, coretan pinjam, hasil darab separa), Rumah Pembahagian sebenar (`pembahagi ) nombor`) dengan langkah tolak & turun digit bertingkat ke bawah, model bar pecahan/masalah harian, serta carta penukaran unit.
   - **Sekolah Menengah (SM):** Pembahagian berulang FSTB/GSTK, garis nombor ketaksamaan berganda, langkah kembangan/pemfaktoran algebra bertingkat, satah Cartes/graf fungsi, serta rajah sudut/geometri.
4. **Prinsip Progresif (*Visual Typewriter*):** Setiap langkah (`Langkah 1` hingga langkah terakhir, `4` hingga `6` langkah mengikut bilangan lajur) mesti mendedahkan perkembangan jalan kira secara berperingkat (digit, pinjam, baki, turun digit, atau sorotan sebutan satu persatu) selari **1-ke-1** dengan teks *typewriter* di bawah, dan berakhir dengan sorotan hijau pada jawapan akhir.

---

## 6. Kawalan Kualiti Pra-*Sprint*, Pembina Bergrid & Pengesah Automatik (v4.2)
1. **Pembina SVG Bergrid (Deterministik) & Semakan *Pilot*:** Apabila menjana atau membaiki modul Bentuk Lazim (`+`, `−`, `×`, `÷`), jana rajah SVG langkah menggunakan **fungsi/skrip pembina bergrid (deterministik)** yang mengira koordinat `x` dan `y` daripada matriks digit/lajur secara automatik — **BUKAN** menaip koordinat `<text>` satu persatu secara manual bagi setiap soalan. Sahkan **1–2 soalan *pilot*** terlebih dahulu sebelum menjana soalan secara pukal (*sprint*).
2. **Penyelarasan `scripts/verify-sr-json.js` & `quiz-engine-sr.html` serta Kunci Pengesah Pedagogi:**
   - Benarkan `steps.length >= 4` (`4` hingga `6+` langkah) untuk Bentuk Lazim tanpa menandakannya sebagai ralat.
   - Tambah amaran/ralat sekiranya dikesan kaedah tolak blok nilai penuh dalam bahagi panjang (contohnya `- 30000` atau `- 60000` untuk pembahagi 1 digit) atau penggunaan `text-anchor="middle"` pada digit hasil bahagi separa yang tidak selari dengan grid lajur.
   - Skrip pengesah (`verify-sr-json.js` dan `verify-sm-json.js`) turut memeriksa bebas label KBAT palsu pada soalan rutin, bebas kebocoran `=` dalam `clue`, serta pematuhan `methods.m1` Bentuk Lazim.
3. **Piawaian Nota Bab Terkini:** Kekalkan format **Soalan di Atas Kad** (sepanduk soalan pada kad visual SVG Nota Bab) dan **`exampleLines`** (`1 tingkat 1 ayat`) sebagai piawaian untuk semua modul baharu.

---

## 7. Piawaian Pencegahan Ralat Kod & Semakan Kendiri Pra-Hantar (*Pre-Delivery Checklist*)
1. **Permulaan Selamat:** Balut permulaan dalam `window.addEventListener('DOMContentLoaded', ...)` dengan semakan kewujudan elemen DOM (`if (!el) return;`) sebelum manipulasi.
2. **Pembersihan Pemasa:** Jalankan `clearInterval()` dan `clearTimeout()` pada baris pertama setiap fungsi penukaran soalan, mod, penutupan modal, atau pertukaran langkah modal bagi mengelakkan teks *typewriter* bertindih atau pemasa bergerak dua kali ganda laju.
3. **Kapsyen, Paksi & Label SVG Anti-Potong:** Gunakan pembungkus lencana berpusat (`x="220"`, lebar maksimum `340–390px` dalam `viewBox="0 0 440 ..."`) dan `maxWidth` pada `fillText()` kanvas supaya teks tidak terkeluar bingkai pada skrin telefon. Pastikan semua label paksi/unit lengkap (termasuk paksi `x` dan `y` pada grid koordinat) serta kedudukan lencana/label tidak bertindih atau terpotong.
4. **Saiz Kanvas Responsif & Skrol Tepat:** Tetapkan dimensi `<canvas>` Kertas Conteng secara dinamik hanya selepas laci dibuka (`display: block` / kelas `.hidden` dibuang), kekalkan dakwat sedia ada semasa `resize` atau pembukaan semula laci pada soalan sama, gunakan viewport boleh skrol (`overflow-y: auto`) dengan ketinggian dalaman kanvas panjang (`620–680px`) dan jalur skrol sentuh (`touch-action: pan-y`), serta hitung koordinat lukisan daripada `getBoundingClientRect()` kanvas.
5. **Modulo Guard Selamat & Penutupan Blok:** Sentiasa guna pengawal panjang tatasusunan (`len > 0`) dan normalisasi modulo positif (`((idx % len) + len) % len`), serta pastikan semua tag HTML, `<script>`, fungsi JS, kurungan `{ }`, dan template literal ditutup sempurna agar kod tidak terpotong.
6. **Semakan Kendiri Pra-Hantar (*Pre-Delivery Checklist*):**
   - **4 Pilihan Unik & Bersih:** Hasilkan tepat 4 pilihan unik (`A, B, C, D`) melalui `buildUniqueOptions()` (`Set()`) dan `fisherYatesShuffle()`, lengkap dengan pengimbang huruf jawapan (`prev1 === prev2` disemak agar tidak berulang `> 2` kali berturut-turut) dan bebas daripada artefak atau tanda kurung pelik pada teks pilihan.
   - **Susunan DOM & Kertas Conteng:** Kekalkan susunan `#visualContainer` → `#optionsGrid` → `#feedbackBanner` → `#scratchpadDrawer` bersama Kertas Conteng 2 lapisan (`templateCanvas` + `drawCanvas` dengan `destination-out`) dan arahan mesra murid tanpa frasa teknikal.
   - **Gaya Liter & Bebas Kebocoran:** Sahkan semua simbol `l`/`ml` menggunakan `.lit-cursive` / `<tspan class="lit-cursive">`, dan tiada kebocoran jawapan pada rajah SVG, petunjuk, atau templat conteng.

---

## 8. Pengajaran Audit & Keselarasan Soalan–Rajah–Silibus
- **Variasi Pool & Kombinasi Mencukupi:** Pastikan variasi kombinasi jam, waktu, hari, bulan, kategori data, atau aktiviti mencukupi (minimum `24–30+` senario) dan dikocok dengan *Fisher-Yates* supaya soalan tidak berulang dalam kitaran 20 soalan.
- **Keselarasan Soalan & Rajah (Slot `?` / `[ ? ]`):** Elemen visual/rajah wajib sepadan dengan teks soalan — jika nilai kategori tertentu belum diketahui dalam soalan, sediakan slot/penanda seperti `?` atau `[ ? ]` pada rajah (legenda/sektor carta pai, piktograf, carta palang, kalendar, atau jadual) tanpa membocorkan jawapannya secara langsung.
- **Tafsiran Data & Had Silibus Tahun 3:** Soalan wajib menguji bacaan dan tafsiran data mengikut tahap silibus semasa (bukan sekadar pengiraan operasi asas yang semua angkanya sudah tertulis penuh), serta **tidak melangkaui silibus** (contohnya tidak mengaitkan peratus `%` pada carta pai mudah Tahun 3, dan tidak menyamakan penyebut berbeza dalam tambah/tolak pecahan Tahun 3).
- **Keselarasan Animasi SVG & *Typewriter*:** Pastikan animasi jarum jam/sorotan SVG dan teks *typewriter* bergerak selari langkah demi langkah (*Step 1 → Step 2 → Step 3...*) dan **berhenti pada langkah terakhir** kecuali diulang (`↻ Ulang Animasi`) atau dilompat manual melalui pil langkah.

---

## 9. Status Kemajuan Semasa, Senarai Fail Legasi & Hala Tuju Pengembangan
- **Tahun 1 — Kelompok 2 (8 Modul, Tema Biru Langit `#0284c7`) — LULUS & Diseragamkan ke Piawaian v4.0 (`docs/LAPORAN_KELOMPOK2_V4.md`):**
  - `Kuiz/kuiz_nombor_tahun1.html` (Bab 1: Nombor Bulat hingga 100 — 28 kad unik)
  - `Kuiz/kuiz_bundar_tahun1.html` (Bab 1: Bundarkan kepada Puluh Terdekat — 26 kad unik)
  - `Kuiz/kuiz_operasi_tahun1.html` (Bab 2: Tambah & Tolak hingga 100 — 26 kad unik)
  - `Kuiz/kuiz_pecahan_tahun1.html` (Bab 3: Pecahan 1/2, 1/4, 2/4, 3/4 — 28 kad unik)
  - `Kuiz/kuiz_wang_tahun1.html` (Bab 4: Wang hingga RM10 — 26 kad unik)
  - `Kuiz/kuiz_masa_tahun1.html` (Bab 5: Masa & Waktu — 26 kad unik)
  - `Kuiz/kuiz_ukuran_tahun1.html` (Bab 6: Ukuran & Sukatan Unit Bukan Piawai — 26 kad unik)
  - `Kuiz/kuiz_bentuk_tahun1.html` (Bab 7: Ruang — Bentuk 3D, 2D & Pola — 26 kad unik)
- **Tahun 2 — Kelompok 1 & Bab 5–10 (10 Modul, Tema Hijau Zamrud `#059669`) — LULUS Piawaian v4.0:**
  - **Kelompok 1 (`docs/LAPORAN_KELOMPOK1_V4.md`):** `kuiz_nombor_tahun2.html`, `kuiz_bundar_tahun2.html`, `kuiz_tambah_tolak_tahun2.html`, `kuiz_darab_bahagi_tahun2.html`.
  - **Bab 5–10:** `kuiz_pecahan_perpuluhan_tahun2.html`, `kuiz_wang_tahun2.html`, `kuiz_masa_tahun2.html`, `kuiz_ukuran_tahun2.html`, `kuiz_bentuk_tahun2.html`, `kuiz_data_tahun2.html`.
- **Senarai Fail Legasi Diarkibkan ke `_archive/` (Telah Dipindahkan — Tiada Pemadaman Kekal):**
  - `_archive/kuiz_pecahan_tahun1.htm` *(asal: `Kuiz/kuiz_pecahan_tahun1.htm`)* — digantikan sepenuhnya oleh `Kuiz/kuiz_pecahan_tahun1.html` (v4.0); tiada rujukan aktif di workspace.
  - `_archive/enjin-kuiz.html` *(asal: `Kuiz/enjin-kuiz.html`)* — enjin prototaip lama; semua modul v4.0 kini berdikari sepenuhnya (*Single-File Self-Contained HTML*). Pautan `dashboard.html` bagi `bundar-puluh` kini dipetakan terus ke `Kuiz/kuiz_bundar_tahun2.html`, manakala topik prototaip Tahun 4 / Tingkatan 1 yang belum dimigrasikan ke v4.0 disalurkan ke `_archive/enjin-kuiz.html` supaya tiada pautan terputus.
- **Matematik Tahun 3 (17 Modul, KSSR Semakan — Tema Ungu Violet `#7c3aed`) — SIAP & DIAUDIT v4.0:**
  1. `Kuiz/kuiz_nombor_tahun3.html` — Nombor Bulat hingga 10 000
  2. `Kuiz/kuiz_tambah_tolak_tahun3.html` — Tambah & Tolak dalam Lingkungan 10 000
  3. `Kuiz/kuiz_darab_bahagi_tahun3.html` — Darab & Bahagi dalam Lingkungan 10 000
  4. `Kuiz/kuiz_pecahan_tahun3.html` — Pecahan Wajar, Setara, Termudah & Tambah/Tolak Penyebut Sama *(Skema Rujukan Utama)*
  5. `Kuiz/kuiz_peratus_tahun3.html` — Asas Peratus (`%`)
  6. `Kuiz/kuiz_perpuluhan_peratus_tahun3.html` — Perpuluhan & Peratus *(hingga 2 tempat perpuluhan)*
  7. `Kuiz/kuiz_pecahan_perpuluhan_tahun3.html` — Pecahan & Perpuluhan
  8. `Kuiz/kuiz_wang_tahun3.html` — Wang hingga RM10 000
  9. `Kuiz/kuiz_masa_tahun3.html` — Masa & Waktu *(bacaan minit, kalendar & perkaitan unit)*
  10. `Kuiz/kuiz_operasi_masa_tahun3.html` — Operasi Masa & Masalah Tempoh
  11. `Kuiz/kuiz_panjang_tahun3.html` — Panjang (`m` & `cm`)
  12. `Kuiz/kuiz_jisim_isipadu_tahun3.html` — Jisim (`kg` & `g`) & Isi Padu Cecair (`l` & `ml`)
  13. `Kuiz/kuiz_tukar_unit_tahun3.html` — Penukaran Unit (Panjang, Jisim & Isi Padu)
  14. `Kuiz/kuiz_prisma_poligon_tahun3.html` — Ruang (Prisma & Poligon)
  15. `Kuiz/kuiz_koordinat_tahun3.html` — Koordinat (Sukuan Pertama)
  16. `Kuiz/kuiz_piktograf_palang_tahun3.html` — Pengurusan Data (Piktograf & Carta Palang)
  17. `Kuiz/kuiz_carta_pai_tahun3.html` — Pengurusan Data (Carta Pai Mudah) *(**Modul Penutup Siri Tahun 3**)*
- **Ringkasan Semakan Audit Tahun 3 yang Telah Dikumpulkan:**
  - Penyeragaman gaya huruf `l` *cursive* (`.lit-cursive` / `<tspan class="lit-cursive">`) pada semua unit `l` dan `ml`.
  - Pelengkapan label paksi `x` dan `y` (grid koordinat) serta pencegahan lencana/label SVG bertindih atau terpotong.
  - Keselarasan soalan & rajah (penanda `?` / `[ ? ]` bagi kategori belum diketahui, bebas kebocoran jawapan), tafsiran data mengikut tahap silibus (tanpa peratus pada carta pai mudah Tahun 3), serta penapisan 4 pilihan unik bebas artefak dan susunan DOM + Kertas Conteng 2 lapisan boleh skrol.
- **Matematik Tahun 4 (Enjin SR + JSON & Single-File):**
  - `Kuiz/kuiz_nombor_bundar_tahun4.html` *(Siap v4.0)*.
  - **Enjin & Pengesah SR:** `quiz-engine-sr.html`, `scripts/verify-sr-json.js`.
  - **Modul JSON Tahun 4 (`data-sr/`):** `data-sr/sample-sr.json`, `data-sr/t4-bab1a-nombor-bundar.json`, `data-sr/t4-bab1b-operasi-asas.json`, `data-sr/t4-bab1c-operasi-bergabung-anu.json`.
- **Sekolah Menengah (KSSM — Seni Bina `Enjin + JSON`):**
  - **Enjin & Alat Semakan:** `quiz-engine-sm.html` (termasuk penapisan `mode: "challenge"` / `challengeOnly: true`), `semak-sm.html`, `scripts/verify-sm-json.js`.
  - **Modul JSON Tingkatan 1 (`data-sm/`):**
    - `data-sm/tingkatan1-bab1a-integer-operasi.json` (Bab 1A: Integer & Operasi — 32 kad statik + 4 penjana / 8 slot = 40 pool)
    - `data-sm/tingkatan1-bab1b-nombor-nisbah.json` (Bab 1B: Nombor Nisbah — 35 kad statik + 5 penjana / 10 slot = 45 pool)
    - `data-sm/tingkatan1-bab2a-faktor-fstb.json` (Bab 2A: Faktor & FSTB — 34 kad statik + 5 penjana / 10 slot = 44 pool)
    - `data-sm/tingkatan1-bab2b-gandaan-gstk.json` (Bab 2B: Gandaan & GSTK — 35 kad statik + 5 penjana / 11 slot = 46 pool)
    - `data-sm/tingkatan1-bab3a-kuasa-dua-punca.json` (Bab 3A: Kuasa Dua & Punca Kuasa Dua — 35 kad statik + 5 penjana / 10 slot = 45 pool)
    - `data-sm/tingkatan1-bab3b-kuasa-tiga-punca.json` (Bab 3B: Kuasa Tiga & Punca Kuasa Tiga — 30 kad statik)
    - `data-sm/tingkatan1-bab4-nisbah-kadar-kadaran.json` (Bab 4: Nisbah, Kadar & Kadaran — 32 kad statik + 6 penjana / 16 slot = 48 pool, termasuk soalan perpuluhan khas Mod Cabaran)
    - `data-sm/sample-sm.json` (Bab 6: Persamaan Linear dalam Satu Pemboleh Ubah — 28 kad statik + 4 penjana / 8 slot = 36 pool)
- **Turutan Pembangunan Seterusnya:**
  - Melengkapkan modul Matematik Tahun 4–6 (v4.0) dan siri modul JSON Sekolah Menengah (Tingkatan 1–5) + bahan pemasaran → Fasa Tutorial Pra-Kuiz, Narasi Suara Opt-In (`🔊`), Bilik Peperiksaan Multi-Topik (UASA Tahun 6, UASA Tingkatan 3, SPM) → Kurikulum **KAFA / UPKK**.
