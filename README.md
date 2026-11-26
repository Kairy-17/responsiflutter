# 🌦️ Aplikasi Cuaca (Responsi Flutter)

Aplikasi ramalan cuaca modern dan responsif yang dibangun menggunakan **Flutter** dan **Dart** dengan menerapkan pola arsitektur **Model-View-ViewModel (MVVM)**, integrasi **REST API Open-Meteo**, penyimpanan lokal (**SharedPreferences**) untuk lokasi favorit & riwayat pencarian, serta manajemen state menggunakan **Provider**.

---

## 📸 Tangkapan Layar (Screenshots)

Berikut adalah tampilan antarmuka dari aplikasi cuaca yang telah diuji dan berjalan secara live:

| 🏠 Home / Weather Screen | 🔍 Search Screen & Favorit | 📋 Hasil Pencarian Kota |
| :---: | :---: | :---: |
| ![Home Screen](screenshots/home_screen.png) | ![Search Screen](screenshots/search_screen.png) | ![Search Results](screenshots/search_results.png) |

---

## 🚀 Fitur Utama

### 1. Home / Weather Screen
- **Nama & Daerah Kota**: Menampilkan nama kota, provinsi/negara terpilih.
- **Kondisi Cuaca Terkini**: Ikon cuaca dinamis serta deskripsi teks cuaca berbasis standar kode WMO (Cerah, Berawan, Gerimis, Hujan Lebat, Badai Petir, dll.).
- **Suhu Saat Ini**: Menampilkan suhu real-time dalam derajat Celsius (°C).
- **Suhu Terasa**: Menampilkan suhu yang dirasakan (*apparent temperature*).
- **Informasi Tambahan Cuaca**:
  - 💧 **Kelembapan Udara** (`relative_humidity_2m` %)
  - 💨 **Kecepatan Angin** (`wind_speed_10m` km/jam)
  - ☔ **Peluang Hujan** (`precipitation_probability_max` %)
  - 🌧️ **Curah Hujan** (`precipitation` mm)
- **Perkiraan Cuaca 7 Hari**: Daftar ramalan cuaca harian mencakup nama hari, tanggal, ikon cuaca, peluang hujan, serta rentang suhu maksimum dan minimum.
- **Tombol Favorit**: Bookmark kota aktif langsung dari AppBar dengan notifikasi snackbar.
- **Pull to Refresh**: Fitur geser ke bawah untuk memperbarui data cuaca secara instan.

### 2. Search / Location Screen
- **Pencarian Kota Real-time**: Input pencarian dengan *debounce timer* untuk efisiensi request ke Geocoding API.
- **Daftar Hasil Pencarian**: Menampilkan nama kota, provinsi/administrasi daerah, negara, dan koordinat.
- **Penyimpanan Lokasi Favorit**: Menandai lokasi sebagai favorit dengan ikon hati (tersimpan di *Local Storage*).
- **Riwayat Pencarian**: Menyimpan riwayat lokasi yang pernah dipilih pengguna dengan opsi hapus riwayat.
- **Pemilihan Lokasi**: Mengetuk kota pada daftar hasil atau favorit akan langsung memuat data cuaca kota tersebut di Home Screen.

### 3. Penanganan Status (State Handling)
- ⏳ **Loading State**: Animasi indikator progres saat data sedang diambil dari API.
- 📭 **Empty State**: Tampilan visual informatif saat hasil pencarian tidak ditemukan atau data belum ada.
- ⚠️ **Error State**: Tampilan pesan galat yang ramah saat terjadi masalah jaringan/server disertai tombol **Coba Lagi** (*Retry*).

---

## 🏛️ Pola Arsitektur: Model-View-ViewModel (MVVM)

Aplikasi ini menggunakan pola arsitektur **MVVM** yang memisahkan logika bisnis, pemrosesan data, dan tampilan antarmuka:

```
lib/
├── models/                  # [MODEL] Struktur Data & Serialisasi JSON
│   ├── location_model.dart  # Model data kota hasil Geocoding API
│   └── weather_model.dart   # Model cuaca saat ini & prakiraan harian
├── services/                # [SERVICE] Komunikasi Eksternal
│   ├── weather_api_service.dart # HTTP Client untuk Open-Meteo REST API
│   └── storage_service.dart     # Penyimpanan lokal SharedPreferences
├── viewmodels/              # [VIEWMODEL] State Management & Logika Bisnis
│   └── weather_viewmodel.dart   # ChangeNotifier penghubung View & Service
├── views/                   # [VIEW] Halaman Antarmuka (UI Screens)
│   ├── home_screen.dart     # Halaman dashboard cuaca
│   └── search_screen.dart   # Halaman pencarian & manajemen favorit
├── widgets/                 # [WIDGET] Komponen UI Modular
│   ├── daily_forecast_card.dart
│   ├── weather_metric_card.dart
│   └── state_views.dart     # Loading, Error, dan Empty State
├── theme/                   # Desain & Tema (Material Design 3)
│   └── app_theme.dart
├── utils/                   # Helper & Pemetaan Kode WMO
│   └── weather_helper.dart
└── main.dart                # Entry Point aplikasi & MultiProvider
```

### Penjelasan Komponen MVVM:
1. **Model (`lib/models/`)**:
   - `LocationModel`: Merepresentasikan entitas lokasi dengan konversi `fromJson` dan `toJson`.
   - `WeatherModel` & `DailyForecast`: Merepresentasikan entitas data cuaca saat ini dan per hari.
2. **ViewModel (`lib/viewmodels/`)**:
   - Menggunakan `ChangeNotifier` dari Flutter framework.
   - Mengelola seluruh state: `currentLocation`, `currentWeather`, `isLoadingWeather`, `weatherError`, `searchResults`, `favorites`, dan `searchHistory`.
   - Menghubungkan permintaan dari View ke `WeatherApiService` dan `StorageService`, kemudian memanggil `notifyListeners()` agar tampilan otomatis ter-render ulang (*recomposition*).
3. **View (`lib/views/` & `lib/widgets/`)**:
   - Berisi antarmuka pengguna (`HomeScreen`, `SearchScreen`).
   - Menggunakan widget `context.watch<WeatherViewModel>()` atau `Consumer` untuk mengamati perubahan data secara reaktif tanpa mencampuradukkan kode logika bisnis di dalam UI.

---

## 🌐 Implementasi REST API (Open-Meteo)

Data cuaca dan pencarian lokasi diambil langsung secara real-time dari layanan resmi **Open-Meteo** (tanpa hardcoded data):

### 1. Geocoding API (Pencarian Lokasi)
- **Endpoint**: `https://geocoding-api.open-meteo.com/v1/search`
- **Metode**: `GET`
- **Parameter**:
  - `name`: Nama kota yang dicari
  - `count`: Jumlah hasil maksimal (10)
  - `language`: Bahasa hasil (`id` / Indonesia)
  - `format`: Format respons (`json`)

### 2. Weather Forecast API (Data Cuaca)
- **Endpoint**: `https://api.open-meteo.com/v1/forecast`
- **Metode**: `GET`
- **Parameter Wajib yang Digunakan**:
  | Parameter API | Keterangan Data |
  | :--- | :--- |
  | `latitude` & `longitude` | Koordinat lintang dan bujur lokasi terpilih |
  | `current.temperature_2m` | Suhu saat ini (°C) |
  | `current.relative_humidity_2m` | Kelembapan udara saat ini (%) |
  | `current.apparent_temperature` | Suhu yang dirasakan (°C) |
  | `current.precipitation` | Curah hujan terkini (mm) |
  | `current.weather_code` | Kode kondisi cuaca (WMO code) |
  | `current.wind_speed_10m` | Kecepatan angin pada ketinggian 10m (km/jam) |
  | `daily.temperature_2m_max` | Suhu maksimum harian (°C) |
  | `daily.temperature_2m_min` | Suhu minimum harian (°C) |
  | `daily.precipitation_probability_max` | Peluang hujan maksimum harian (%) |
  | `daily.weather_code` | Kode cuaca perkiraan harian |
  | `timezone=auto` | Menyesuaikan zona waktu otomatis sesuai lokasi |

---

## 💾 Implementasi Local Storage

Penyimpanan lokal diimplementasikan menggunakan package **`shared_preferences`**:
- **Favorit (`saved_favorite_locations`)**: Menyimpan daftar kota favorit dalam bentuk serialisasi JSON string list. Data tetap tersimpan dan langsung ditampilkan saat aplikasi ditutup lalu dibuka kembali.
- **Riwayat Pencarian (`saved_search_history`)**: Menyimpan hingga 10 riwayat lokasi yang terakhir dilihat pengguna.
- **Lokasi Terakhir (`saved_last_location`)**: Mengingat kota terakhir yang dipilih pengguna sehingga aplikasi langsung menampilkan cuaca kota tersebut saat dibuka berikutnya.

---

## ⚙️ Cara Menjalankan Proyek

1. **Pastikan Flutter SDK sudah terpasang** (versi 3.13 ke atas):
   ```bash
   flutter --version
   ```
2. **Clone repositori**:
   ```bash
   git clone https://github.com/Kairy-17/responsiflutter.git
   cd responsiflutter
   ```
3. **Unduh seluruh dependensi**:
   ```bash
   flutter pub get
   ```
4. **Jalankan pengujian unit (Unit Tests)**:
   ```bash
   flutter test
   ```
5. **Jalankan aplikasi di emulator / perangkat / Chrome**:
   ```bash
   # Di Chrome (Web)
   flutter run -d chrome

   # Di Windows Desktop
   flutter run -d windows

   # Di Emulator Android
   flutter run
   ```

---

## 📦 Informasi Pengumpulan

- **Link Form Pengumpulan**: [Google Forms](https://forms.gle/vz5LUdPVZmJ2F5uKA)
- **Batas Pengumpulan**: 26 November 2026, Pukul 10.00 Pagi
- **Video Penjelasan**: Skrip panduan presentasi video tersedia di file [`SCRIPT_VIDEO_PRESENTASI.md`](SCRIPT_VIDEO_PRESENTASI.md).
- **Panduan GitHub**: Panduan membuat repo dan upload kode tersedia di [`PANDUAN_GIT_DAN_PENGUMPULAN.md`](PANDUAN_GIT_DAN_PENGUMPULAN.md).
