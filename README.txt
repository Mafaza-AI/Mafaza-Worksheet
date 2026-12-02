GENERATOR PROMPT WORKSHEET ANAK - PAKET GITHUB PAGES

ISI PAKET
- index.template.html : sumber halaman (berisi penanda alamat situs untuk pratinjau WhatsApp)
- index.html          : hasil jadi (dibuat ulang otomatis oleh file .bat)
- Mafaza_GP.png       : logo transparan (halaman, ikon tab browser, pratinjau WhatsApp)
- Mafaza_GP_asli.png  : logo ukuran asli (arsip, tidak dipakai situs)
- deploy-github.bat   : PEMASANGAN PERTAMA: membuat repository baru dan mengaktifkan Pages
- update-github.bat   : MEMPERBARUI repository yang SUDAH ADA di GitHub
- .nojekyll           : agar GitHub Pages menayangkan file apa adanya

A. MEMPERBARUI SITUS YANG SUDAH ADA (update-github.bat)
1. Ekstrak seluruh isi zip ke satu folder (jangan pisahkan file).
2. Pasang Git bila belum ada: https://git-scm.com/download/win
3. Klik dua kali update-github.bat.
4. Pertama kali, ketik repository kamu: USERNAME/NAMA-REPO (atau alamat lengkap github.com). Berikutnya nama repository diingat di .deploy.cfg.
5. Skrip akan: mengunduh isi repository, menyalin file terbaru, mengisi alamat pratinjau WhatsApp, lalu mengirim (push) ke GitHub.
   - Saat pertama kali, jendela login GitHub bisa muncul. Akun harus punya izin menulis ke repository.
   - File lain di repository (mis. README milikmu) tidak dihapus.
   - Jika tidak ada perubahan, skrip berhenti dengan pesan "Tidak ada perubahan".
   - Riwayat lama tetap tersimpan di GitHub (Commits), jadi versi sebelumnya bisa dikembalikan.
6. Tunggu 1-3 menit, lalu buka situs dan tekan Ctrl+F5 agar tidak memakai cache lama.
Catatan: jika folder ekstrak ini sudah berupa repository git (ada folder .git), skrip memakainya langsung.

B. PEMASANGAN PERTAMA (deploy-github.bat)
1. Ekstrak zip, klik dua kali deploy-github.bat, isi username GitHub dan nama repository.
2. Ada GitHub CLI (https://cli.github.com): repository dibuat dan Pages diaktifkan otomatis.
   Tanpa GitHub CLI: buat repository kosong (Public) di github.com/new, lalu ikuti petunjuk di layar.
3. Situs aktif di https://USERNAME.github.io/NAMA-REPO/ dalam 1-3 menit.

PRATINJAU WHATSAPP
- Judul: Mafaza GP - Generator Prompt. Deskripsi: Generator Prompt Komik Anak. Gambar: Mafaza_GP.png.
- WhatsApp menyimpan pratinjau lama. Jika belum berubah, kirim link dengan tambahan ?v=3 di belakangnya.
- Repository harus Public agar WhatsApp bisa membaca gambarnya.

PENTING
- Ubah index.template.html (bukan index.html) bila ingin mengedit sendiri; index.html dibuat ulang oleh file .bat.
- Materi PDF dibaca dengan pdf.js yang dimuat dari internet saat dipakai; DOCX dan TXT dibaca langsung di browser.
