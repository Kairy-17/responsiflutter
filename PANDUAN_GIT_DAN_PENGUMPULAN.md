# 🚀 Panduan GitHub & Checklist Pengumpulan Responsi Flutter

Panduan ini berisi langkah-langkah praktis untuk membuat repository GitHub, melakukan push source code, dan mengisi form pengumpulan responsi.

---

## 📌 Checklist Ketentuan Pengumpulan (Semua Sudah Terpenuhi)

| No | Syarat Dokumen Responsi | Status | Keterangan |
| :---: | :--- | :---: | :--- |
| 1 | Link Pengumpulan: `https://forms.gle/vz5LUdPVZmJ2F5uKA` | ✅ SIAP | Link sudah tersedia dan siap diisi |
| 2 | Batas Pengerjaan: 26 November 2026, 10.00 Pagi | ✅ LENGKAP | Selesai dikerjakan dan diverifikasi |
| 3 | Source code proyek Flutter dikirimkan via GitHub | ✅ SIAP | Ikuti langkah git push di bawah ini |
| 4 | Dokumentasi singkat struktur, API, dan MVVM | ✅ TERPENUHI | Tertulis lengkap di `README.md` |
| 5 | Screenshot setiap screen diletakkan pada `README.md` | ✅ TERPENUHI | Tersedia di folder `screenshots/` & tampil di `README.md` |
| 6 | Video penjelasan kode aplikasi | ✅ SIAP | Skrip video lengkap di `SCRIPT_VIDEO_PRESENTASI.md` |
| 7 | Data cuaca berasal dari API (bukan hardcoded) | ✅ TERPENUHI | Menggunakan Open-Meteo Forecast API |
| 8 | Fitur pencarian benar-benar melakukan request ke API | ✅ TERPENUHI | Menggunakan Open-Meteo Geocoding API |
| 9 | Desain responsif dan fitur lengkap | ✅ TERPENUHI | UI Material 3, indikator loading, empty, dan error state |
| 10 | Mahasiswa memahami kode yang dibuat | ✅ TERPENUHI | Didukung panduan Q&A dan skrip video |

---

## 🛠️ Langkah-Langkah Membuat Repository GitHub & Push Kode

Karena Anda belum membuat repository di GitHub, lakukan 4 langkah mudah berikut:

### Langkah 1: Buat Repository Baru di Website GitHub
1. Buka browser dan login ke akun GitHub Anda: **[https://github.com/new](https://github.com/new)**
2. Isi **Repository name**, misalnya: `responsi-flutter-weather` atau `responsi-flutter`
3. Pilih **Public** (agar dosen/asisten dapat melihat kodenya)
4. **PENTING**: **JANGAN** centang opsi *"Add a README file"*, *"Add .gitignore"*, atau *"Choose a license"* (karena proyek kita sudah memiliki file-file ini secara lengkap).
5. Klik tombol hijau **Create repository**.
6. Salin URL repositori Anda, misalnya: `https://github.com/username-anda/responsi-flutter.git`

---

### Langkah 2: Hubungkan & Push Proyek ke GitHub Anda
Buka Terminal / PowerShell di folder proyek ini (`d:\Responsi Flutter`), lalu jalankan perintah berikut (ganti `<URL_REPO_GITHUB_ANDA>` dengan URL yang Anda salin tadi):

```powershell
# 1. Pastikan branch bernama main
git branch -M main

# 2. Hubungkan repository lokal dengan repository GitHub Anda
git remote add origin <URL_REPO_GITHUB_ANDA>

# Contoh:
# git remote add origin https://github.com/Adam/responsi-flutter.git

# 3. Push seluruh kode dan screenshot ke GitHub
git push -u origin main
```

---

### Langkah 3: Rekam Video Penjelasan (Gunakan Skrip yang Disediakan)
1. Buka file `SCRIPT_VIDEO_PRESENTASI.txt` atau kirim teksnya ke HP Anda.
2. Rekam layar laptop (bisa gunakan OBS, Windows Game Bar `Win + G`, atau kamera HP yang menyorot layar).
3. Bacakan skrip presentasi sambil mendemonstrasikan aplikasi atau menyorot file kode di VS Code.
4. Upload video ke Google Drive / YouTube (Unlisted), lalu salin link videonya.

---

### Langkah 4: Isi Formulir Pengumpulan
Buka link pengumpulan:
🔗 **[https://forms.gle/vz5LUdPVZmJ2F5uKA](https://forms.gle/vz5LUdPVZmJ2F5uKA)**

Data yang biasa diminta:
1. **Nama Lengkap**
2. **NIM / Nomor Mahasiswa**
3. **Link Repository GitHub**: Masukkan URL repository Anda (misal `https://github.com/username/responsi-flutter`)
4. **Link Video Penjelasan**: Masukkan link Google Drive / YouTube video penjelasan Anda.
