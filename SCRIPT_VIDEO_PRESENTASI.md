# 🎬 SKRIP PENJELASAN KODE VIDEO PRESENTASI
## RESPONSI FLUTTER - APLIKASI CUACA (OPEN-METEO API & MVVM)

> **Catatan Penggunaan:**
> Skrip ini dirancang khusus untuk dibaca atau dihafal saat merekam video penjelasan aplikasi responsi Flutter. Bagian dalam tanda kurung siku `[TAMPILKAN LAYAR / AKSI]` adalah instruksi apa yang harus Anda sorot di layar laptop/HP saat Anda berbicara.
> Anda dapat menyalin teks ini ke HP Anda untuk dijadikan catatan (*teleprompter*) saat merekam!

---

### ⏱️ ESTIMASI DURASI: 5 - 8 MENIT

---

### BAGIAN 1: PEMBUKAAN & PERKENALAN (± 45 Detik)

**[TAMPILKAN LAYAR: Visual Studio Code menampilkan struktur proyek atau layar awal aplikasi]**

> "Halo, selamat pagi/siang/sore kepada Bapak/Ibu dosen pengampu dan asisten praktikum. 
> Perkenalkan, nama saya **[Sebutkan Nama Anda]** dengan NIM **[Sebutkan NIM Anda]**.
> 
> Pada kesempatan kali ini, saya akan mempresentasikan hasil pengerjaan Responsi Flutter saya, yaitu **Aplikasi Perkiraan Cuaca Real-Time** yang dibangun dengan bahasa pemrograman **Dart** dan framework **Flutter**.
> 
> Aplikasi ini mengintegrasikan **REST API dari Open-Meteo**, menggunakan penyimpanan lokal **SharedPreferences**, state management **Provider**, serta menerapkan pola arsitektur **Model-View-ViewModel (MVVM)**."

---

### BAGIAN 2: GAMBARAN UMUM & FITUR APLIKASI (± 1 Menit)

**[TAMPILKAN LAYAR: Aplikasi berjalan di Emulator/Chrome/Device]**

> "Aplikasi ini dirancang untuk memenuhi seluruh kriteria teknis dan fungsional yang ada pada lembar responsi. Fitur utamanya mencakup:
> 
> 1. **Home Screen**: Menampilkan informasi cuaca kota saat ini, mulai dari kondisi cuaca, suhu terkini, suhu yang dirasakan (*apparent temperature*), kelembapan udara, kecepatan angin, curah hujan, peluang hujan, hingga prakiraan cuaca 7 hari ke depan.
> 2. **Search Screen**: Fitur pencarian lokasi kota berbasis Geocoding API secara real-time.
> 3. **Fitur Favorit & Riwayat**: Kemampuan menyimpan kota ke dalam daftar favorit serta melihat riwayat pencarian yang tersimpan secara permanen di memori lokal perangkat.
> 4. **Penanganan State Komprehensif**: Menangani kondisi loading, data kosong, serta error handling saat koneksi internet terganggu."

---

### BAGIAN 3: PENJELASAN ARSITEKTUR MVVM (± 1.5 Menit)

**[TAMPILKAN LAYAR: Buka folder explorer di VS Code: `lib/models`, `lib/services`, `lib/viewmodels`, `lib/views`]**

> "Sekarang saya akan menjelaskan struktur arsitektur kode aplikasi ini. Sesuai ketentuan, aplikasi wajib menerapkan arsitektur **MVVM (Model-View-ViewModel)**. Di sini saya membagi proyek ke dalam beberapa folder yang rapi:
> 
> 1. **Folder `models/`**:
>    - Di sini terdapat file `location_model.dart` dan `weather_model.dart`.
>    - File model ini bertanggung jawab mengonversi (*parsing*) data mentah dari format JSON respons Open-Meteo API menjadi objek Dart bertipe kuat (*type-safe*), menggunakan *factory method* `fromJson` dan konversi `toJson`.
> 
> 2. **Folder `services/`**:
>    - Berisi `weather_api_service.dart` yang menangani semua HTTP Request metode `GET` ke Open-Meteo API, baik untuk *Geocoding API* maupun *Weather Forecast API*.
>    - Serta `storage_service.dart` yang bertugas membaca dan menulis data favorit dan riwayat pencarian ke penyimpanan lokal perangkat menggunakan library **`shared_preferences`**.
> 
> 3. **Folder `viewmodels/`**:
>    - Berisi `weather_viewmodel.dart` yang meng-extends `ChangeNotifier`.
>    - ViewModel ini adalah otak logika bisnis aplikasi. Ia memegang *state* data cuaca, status loading, pesan error, daftar hasil pencarian, dan daftar favorit. Ketika ada perubahan data, ViewModel memanggil `notifyListeners()`.
> 
> 4. **Folder `views/` dan `widgets/`**:
>    - Berisi antarmuka pengguna seperti `home_screen.dart` dan `search_screen.dart`.
>    - View bertindak murni sebagai penampil data dan pengirim aksi ke ViewModel melalui widget `Provider` (`context.watch` atau `context.read`), sehingga logika bisnis dan tampilan benar-benar terpisah secara bersih (*separation of concerns*)."

---

### BAGIAN 4: IMPLEMENTASI REST API OPEN-METEO (± 1.5 Menit)

**[TAMPILKAN LAYAR: Buka file `lib/services/weather_api_service.dart`]**

> "Mari kita lihat bagaimana implementasi networking REST API dilakukan pada file `weather_api_service.dart`.
> 
> Pertama, untuk fitur pencarian lokasi, kita membuat fungsi `searchLocations(String query)`.
> Fungsi ini mengirimkan HTTP GET ke endpoint:
> `https://geocoding-api.open-meteo.com/v1/search` dengan parameter `name`, `count=10`, `language=id`, dan `format=json`.
> Data yang diterima kemudian di-parse menjadi `List<LocationModel>`.
> 
> Kedua, untuk data cuaca, kita membuat fungsi `fetchWeather(latitude, longitude)`.
> Fungsi ini mengirimkan HTTP GET ke endpoint:
> `https://api.open-meteo.com/v1/forecast`.
> Parameter yang dikirimkan persis sesuai dengan tabel wajib pada dokumen responsi:
> - `current.temperature_2m` untuk suhu saat ini
> - `current.relative_humidity_2m` untuk kelembapan
> - `current.apparent_temperature` untuk suhu yang dirasakan
> - `current.precipitation` untuk curah hujan
> - `current.weather_code` untuk kode cuaca standar WMO
> - `current.wind_speed_10m` untuk kecepatan angin
> - Serta parameter `daily` untuk suhu maksimum, minimum, dan `precipitation_probability_max` untuk peluang hujan harian.
> 
> Kita juga melengkapi service ini dengan *timeout* 15 detik dan blok `try-catch` untuk menangani `SocketException` saat offline atau `TimeoutException` jika server lambat."

---

### BAGIAN 5: LOCAL STORAGE & STATE MANAGEMENT (± 1 Menit)

**[TAMPILKAN LAYAR: Buka file `lib/services/storage_service.dart` dan `lib/viewmodels/weather_viewmodel.dart`]**

> "Untuk persistensi data, pada `storage_service.dart`, kita menggunakan **SharedPreferences**.
> Data favorit dan riwayat pencarian di-encode ke format JSON String dan disimpan dalam `List<String>`.
> Ketika aplikasi dibuka kembali, method `initialize()` pada ViewModel akan secara otomatis memuat data favorit, riwayat, dan lokasi terakhir yang dibuka, sehingga pengguna tidak perlu mencari ulang.
> 
> Untuk State Management, di `main.dart` kita mendaftarkan `ChangeNotifierProvider` yang membungkus seluruh aplikasi. Dengan Provider, kita bisa mengelola state secara reaktif tanpa perlu *prop drilling*, serta menggunakan widget `StatefulWidget` pada `SearchScreen` untuk menangani kontroler teks dan *debounce timer* agar pencarian tidak membebani kuota API."

---

### BAGIAN 6: DEMO APLIKASI & PEMENUHAN SYARAT (± 1.5 Menit)

**[TAMPILKAN LAYAR: Jalankan dan rekam demo interaksi aplikasi]**

> "Sekarang kita demonstrasikan aplikasinya:
> 
> 1. **Layar Utama**: Saat aplikasi dibuka, secara default atau berdasarkan lokasi terakhir, cuaca kota **Jakarta** langsung tampil dengan suhu, kelembapan, angin, dan prakiraan 7 hari ke depan. Semua data ini murni berasal dari API Open-Meteo secara live.
> 2. **Menyimpan Favorit**: Kita bisa menekan tombol hati di pojok kanan atas. Maka kota Jakarta otomatis tersimpan ke daftar favorit.
> 3. **Pencarian Kota**: Kita tekan tombol pencarian, lalu ketik misalnya **'Bandung'**.
>    - Dapat dilihat bahwa aplikasi langsung memanggil Geocoding API dan menampilkan hasil seperti 'Kota Bandung, Jawa Barat'.
> 4. **Memilih Kota**: Ketika kita mengetuk salah satu hasil pencarian, aplikasi langsung kembali ke Home Screen dan memperbarui data cuaca sesuai koordinat kota Bandung.
> 5. **Melihat Riwayat & Favorit**: Jika kita masuk kembali ke layar pencarian, kota Bandung sudah tercatat di riwayat pencarian, dan kota favorit yang sudah disimpan tetap ada di sana."

---

### BAGIAN 7: PENUTUP (± 30 Detik)

**[TAMPILKAN LAYAR: Visual Studio Code atau tampilan README.md]**

> "Demikian penjelasan implementasi kode dan demo aplikasi Responsi Flutter yang telah saya buat.
> Seluruh persyaratan mulai dari arsitektur MVVM, REST API GET, SharedPreferences, responsivitas UI Material 3, hingga pengujian kode dengan `flutter analyze` dan `flutter test` telah berhasil terpenuhi dengan hasil 0 issue dan lulus pengujian.
> 
> Kode sumber lengkap telah di-push ke repositori GitHub saya dan link pengumpulan Google Forms telah siap dikirimkan.
> 
> Terima kasih atas perhatian Bapak/Ibu dosen dan asisten. Mohon maaf apabila ada kekurangan. Selamat pagi/siang/sore."

---
*(Selesai)*
