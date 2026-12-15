# Panduan Auto-Backup 10:00 AM & 10:00 PM (Google Drive & GitHub)
**Projek:** `DigiSchool.my` (`c:\Users\aziza\OneDrive\Desktop\digischool_web`)  
**Skrip Utama:** `scripts/auto_backup_10am_10pm.ps1`

---

## 1. Mekanisme Sandaran & Anti-Kegagalan Senyap
- **Sandaran Sehala Google Drive (`robocopy /MIR`):**
  - Sumber: `c:\Users\aziza\OneDrive\Desktop\digischool_web`
  - Sasaran: `G:\My Drive\DigiSchool_Backup\digischool_web`
  - **Sehala Sahaja:** Sebarang suntingan atau pemadaman fail di folder Google Drive **tidak akan mengubah fail asal di laptop**; larian berikutnya akan memulihkan semula cerminan sehala dari laptop ke Google Drive.
  - Folder `logs/`, `.git/`, `.vscode/` dan fail sementara (`*.tmp`, `~$*`) dikecualikan daripada salinan.
- **Sandaran GitHub (`git status` → `git add -A` → `git commit` → `git push`):**
  - Hanya melakukan `commit` dan `push` apabila terdapat perubahan baharu atau *commit* tempatan yang belum dihantar (termasuk pengesanan cabang tanpa *upstream* `@{u}`).
  - Fail `.gitignore` mengecualikan `logs/`, `*.tmp`, dan `~$*` daripada sejarah Git supaya penulisan log setiap larian tidak mencetuskan *commit* kosong.
- **Log & Kod Keluar (*Anti-Silent Failure*):**
  - Setiap larian merekod log terperinci ke `logs/auto_backup.log` dan status ringkas ke `logs/last_status.txt`.
  - Arahan asli (`robocopy`, `git`) dijalankan melalui pembungkus `Invoke-Native` supaya output `stderr` biasa tidak mencetuskan ralat palsu PowerShell (`$ErrorActionPreference = "Stop"`), dan mod bukan interaktif (`GCM_INTERACTIVE=never`, `GIT_TERMINAL_PROMPT=0`) mengelakkan Task Scheduler tergantung.
  - Jika Google Drive **atau** GitHub gagal, skrip memulangkan kod keluar `1` supaya Windows Task Scheduler (`Last Task Result`) memaparkan ralat dengan jelas.

---

## 2. Langkah Melengkapkan Sambungan Git & GitHub (Sekali Sahaja)
Jalankan arahan berikut di **PowerShell** jika Git/GitHub belum disediakan:

1. **Pasang Git untuk Windows:**
   ```powershell
   winget install --id Git.Git -e
   ```
   *(Tutup dan buka semula PowerShell selepas pemasangan selesai.)*

2. **Mulakan Repositori & Tetapkan Identiti Git:**
   ```powershell
   cd "c:\Users\aziza\OneDrive\Desktop\digischool_web"
   git init -b main
   git config user.name "Nama Anda"
   git config user.email "emel-github-anda@example.com"
   ```

3. **Pautkan Remote GitHub & Log Masuk (`push` pertama):**
   ```powershell
   git remote add origin https://github.com/<username-github>/digischool-web.git
   git add -A
   git commit -m "Initial DigiSchool v4.0 backup"
   git push -u origin main
   ```
   *(Git Credential Manager akan membuka tetingkap log masuk GitHub semasa `git push` pertama dan menyimpan kelayakan dalam Windows Credential Manager.)*

---

## 3. Pendaftaran & Ujian Windows Task Scheduler (10:00 AM & 10:00 PM)
- **Daftar / Kemas kini Jadual Tugas Harian (10:00 AM & 10:00 PM):**
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File "c:\Users\aziza\OneDrive\Desktop\digischool_web\scripts\auto_backup_10am_10pm.ps1" -RegisterTasks
  ```
- **Uji Larian Manual & Semak Status:**
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File "c:\Users\aziza\OneDrive\Desktop\digischool_web\scripts\auto_backup_10am_10pm.ps1"
  Get-Content "c:\Users\aziza\OneDrive\Desktop\digischool_web\logs\last_status.txt"
  ```
