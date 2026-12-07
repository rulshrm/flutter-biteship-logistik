# Biteship Logistik (`biteship_logistik`)

Aplikasi logistik dan pengecekan tarif pengiriman kurir lokal Indonesia berbasis **Flutter** yang mengimplementasikan konsumsi **REST API** menggunakan layanan **Biteship API**. Proyek ini menerapkan arsitektur berlapis (*Layered Architecture*) dengan pemisahan antara *Models*, *Services*, *Providers* (`ChangeNotifier`), dan *UI Layer*.

---

## Arsitektur & Implementasi REST API

| Konsep | Implementasi pada Proyek | Lokasi File |
| :--- | :--- | :--- |
| **Protokol & Metode HTTP** | Permintaan data ke server menggunakan `http.get` dan pengiriman *payload* JSON menggunakan `http.post` | `lib/services/biteship_service.dart` |
| **Validasi Kode Status** | Penanganan respons sukses pada kode status `200 OK` dan `201 Created` | `lib/services/biteship_service.dart` |
| **Serialisasi JSON** | Konversi data `JSON` (`jsonDecode` & `jsonEncode`) ke objek Dart melalui factory `fromJson` | `lib/models/*.dart` |
| **State Management** | Pengelolaan *state* pencarian wilayah, filter kurir, status *loading*, dan proses pembuatan resi dengan `ChangeNotifier` (`Provider`) | `lib/providers/logistik_provider.dart` |
| **Keamanan & Error Handling** | Penyimpanan API Key melalui `.env` (`flutter_dotenv`) serta penanganan galat menggunakan blok `try-catch` dan `TimeoutException` | `.env`, `lib/services/biteship_service.dart` |

---

## Endpoint API yang Digunakan

Seluruh komunikasi dilakukan terhadap server **Biteship API** (`https://api.biteship.com/v1`) menggunakan header autentikasi `Authorization: <API_KEY>` dan `Content-Type: application/json`:

| Operasi | Metode | Endpoint | Deskripsi |
| :--- | :-: | :--- | :--- |
| **Pencarian Wilayah** | `GET` | `/maps/areas?countries=ID&input={query}&type=single` | Mengambil data kecamatan, kota/kabupaten, provinsi, dan kode pos di Indonesia |
| **Cek Tarif Kurir** | `POST` | `/rates/couriers` | Mengirimkan JSON asal, tujuan, dan berat paket untuk mendapatkan tarif serta estimasi dari berbagai ekspedisi lokal (JNE, J&T, SiCepat, AnterAja, TIKI, POS, Lion Parcel) |
| **Buat Order & Resi** | `POST` | `/orders` | Mengirimkan detail pengirim, penerima, barang, dan layanan kurir terpilih untuk menghasilkan ID order dan nomor resi (*waybill*) |

---

## Fitur Utama

* **Pencarian Wilayah Indonesia (*Autocomplete*):** Pencarian kecamatan, kota, atau kode pos secara *real-time* dilengkapi *debounce* untuk efisiensi permintaan jaringan.
* **Perbandingan Tarif Multi-Kurir:** Menampilkan daftar layanan pengiriman dari berbagai ekspedisi di Indonesia yang diurutkan dari tarif termurah, lengkap dengan *filter* berdasarkan nama kurir.
* **Simulasi Pembuatan Order & Nomor Resi (*Waybill*):** Formulir pengiriman paket yang menghasilkan nomor resi otomatis dari server Biteship Sandbox beserta fitur salin resi ke *clipboard*.

---

## Struktur Direktori

- `biteship_logistik/`
  - `.env` — Variabel environment lokal (diabaikan oleh Git).
  - `.env.example` — Template konfigurasi environment untuk repositori.
  - `pubspec.yaml` — Konfigurasi dependensi dan aset proyek.
  - `lib/`
    - `main.dart` — Entry point, inisialisasi dotenv dan `ChangeNotifierProvider`.
    - `models/`
      - `area_model.dart` — Model data wilayah (kecamatan, kota, dan kode pos).
      - `rate_model.dart` — Model tarif dan layanan kurir.
      - `order_model.dart` — Model respons pembuatan order dan nomor resi.
    - `services/`
      - `biteship_service.dart` — Implementasi HTTP `GET` dan `POST` ke Biteship API.
    - `providers/`
      - `logistik_provider.dart` — Logika bisnis dan state management menggunakan `ChangeNotifier`.
    - `pages/`
      - `logistik_page.dart` — Antarmuka utama, pencarian wilayah, dan formulir resi.

---

## Persyaratan & Dependensi

* **Flutter SDK** (`^3.0.0` atau versi terbaru)
* Akun **Biteship** untuk mendapatkan **Test API Key** (`biteship_test.*`)
* Pustaka pada `pubspec.yaml`:
  * `http` — Komunikasi HTTP (`GET` & `POST`) ke REST API
  * `provider` — Manajemen *state* reaktif berbasis `ChangeNotifier`
  * `flutter_dotenv` — Pembacaan konfigurasi variabel lingkungan dari file `.env`

---

## Konfigurasi & Cara Menjalankan Proyek

1. **Clone repositori dan masuk ke direktori proyek:**

   ```bash
   https://github.com/rulshrm/flutter-biteship-logistik.git
   cd biteship_logistik
   ```

2. **Siapkan file environment (`.env`):**

   Salin file `.env.example` menjadi `.env`, lalu masukkan **Test API Key** dari dashboard Biteship Anda:

   ```bash
   cp .env.example .env
   ```

   Isi file `.env`:

   ```env
   BITESHIP_API_KEY=biteship_test.GANTI_DENGAN_API_KEY_ANDA
   ```

3. **Unduh seluruh dependensi proyek:**

   ```bash
   flutter pub get
   ```

4. **Jalankan aplikasi:**

   * Melalui **Peramban Web** (*Microsoft Edge* / *Google Chrome*):
     ```bash
     flutter run -d edge
     ```
     atau
     ```bash
     flutter run -d chrome
     ```
   * Melalui **Emulator / Perangkat Terhubung**:
     ```bash
     flutter run
     ```