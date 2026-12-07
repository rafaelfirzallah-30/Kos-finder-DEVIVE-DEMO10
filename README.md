# Worksheet 10 — KosFinder Device Demo (STANDALONE)

Aplikasi Flutter mandiri untuk praktikum **Advanced Mobile Features & Device Integration** (Kamera/Galeri, GPS & Runtime Permissions, Penyimpanan Draft Lokal, Sensor Accelerometer, serta Pengayaan Opsional Supabase Storage).

**Tidak memerlukan login, tabel database, atau source code dari Worksheet 9.**

---

## Struktur Utama Project

```text
lib/
  main.dart
  cloud_config.dart
  pages/
    device_demo_page.dart
    sensor_demo_page.dart
  services/
    draft_repository.dart
    device_location_service.dart
    photo_upload_service.dart
sql/
  storage_policy.sql
test/
  widget_test.dart
```

---

## Cara Menjalankan

### 1. Mode Lokal / Offline (Wajib — Tanpa Akun Supabase)

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

### 2. Mode Cloud Opsional (Pengayaan Supabase Storage)

1. Buat project Supabase baru.
2. Buka **Authentication → Settings/Providers**, aktifkan **Allow anonymous sign-ins**.
3. Buka **Storage → New bucket**, buat bucket `kosfinder-demo` (`Public: ON`, limit `5 MB`, MIME `image/jpeg` dan `image/png`).
4. Jalankan SQL pada [sql/storage_policy.sql](sql/storage_policy.sql) di **SQL Editor**.
5. Jalankan aplikasi dengan `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

---

## Verifikasi Otomatis

- `flutter analyze` → `No issues found!`
- `flutter test` → `All tests passed!` (smoke test `KosFinderDeviceApp` pada `test/widget_test.dart`)

---

## Pengujian Terstruktur (Tabel K — Isi Setelah Uji di Perangkat)

| No. | Kasus Uji | Hasil yang Diharapkan | Status / Bukti |
| --- | --- | --- | --- |
| 1 | Foto via kamera | Pratinjau tampil; tersalin ke documents | *(isi setelah uji di perangkat)* |
| 2 | Foto via galeri | Pratinjau tampil | *(isi setelah uji di perangkat)* |
| 3 | Batalkan galeri | Aplikasi stabil, foto sebelumnya tetap | *(isi setelah uji di perangkat)* |
| 4 | Galeri/kamera tidak diizinkan | Muncul pesan; aplikasi tetap berjalan | *(isi setelah uji di perangkat)* |
| 5 | GPS diberikan | Koordinat tampil | *(isi setelah uji di perangkat)* |
| 6 | GPS ditolak | Pesan kesalahan; draft masih dapat disimpan | *(isi setelah uji di perangkat)* |
| 7 | GPS nonaktif | Aksi membuka pengaturan tersedia | *(isi setelah uji di perangkat)* |
| 8 | Buka ulang aplikasi | Nama, foto, lokasi lokal dipulihkan | *(isi setelah uji di perangkat)* |
| 9 | Tanpa internet | Penyimpanan draft lokal tetap berfungsi | *(isi setelah uji di perangkat)* |
| 10* | Upload cloud berhasil | File muncul di bucket folder UUID | *(opsional)* |
| 11* | Upload saat offline | Gagal dengan pesan; draft tetap ada | *(opsional)* |
| 12* | Sensor digerakkan | Nilai sumbu berubah / ditangani jika absen | *(opsional)* |

---

## Jawaban Pertanyaan Praktik & Refleksi

### Praktik 2 — Foto & Draft Lokal
1. **Mengapa foto tidak cukup disimpan sebagai path dari `image_picker` saja?**
   Path hasil `image_picker` (`XFile`) dapat menunjuk ke direktori cache sementara sistem operasi yang sewaktu-waktu dapat dibersihkan oleh OS atau tidak lagi dapat diakses saat aplikasi dibuka ulang. Dengan menyalin file ke `ApplicationDocumentsDirectory`, foto tersimpan permanen di ruang penyimpanan milik aplikasi.
2. **Apa yang terjadi pada draft lokal jika aplikasi di-uninstall atau data aplikasinya dihapus?**
   Seluruh data `SharedPreferences` (metadata JSON draft) maupun folder `ApplicationDocumentsDirectory` (file foto permanen) akan ikut terhapus oleh sistem operasi karena penyimpanan lokal terikat pada paket aplikasi tersebut.

### Praktik 3 — GPS & Izin Perangkat
- **Mengapa aplikasi tidak boleh memaksa pengguna memberikan izin GPS untuk memakai galeri?**
  Karena fitur kamera/galeri dan pengisian draft dapat bekerja secara mandiri tanpa lokasi. Memaksa izin lokasi melanggar prinsip *least privilege* / kenyamanan pengguna; aplikasi harus tetap dapat dipakai dengan baik walaupun izin lokasi ditolak.

### Praktik 5 — Pengayaan Cloud (Supabase)
1. **Mengapa akun anonymous tetap dapat menggunakan policy `to authenticated`?**
   Karena `signInAnonymously()` tetap membuat entitas user nyata pada Supabase Auth lengkap dengan session JWT dan `auth.uid()` unik yang menggunakan role PostgreSQL `authenticated`.
2. **Mengapa tidak boleh mengganti policy dengan `with check (true)` untuk semua pengguna?**
   Jika `with check (true)` dipakai, siapa pun dapat mengunggah atau menimpa file di folder milik pengguna lain tanpa batasan `auth.uid()`, sehingga membuka celah penyalahgunaan penyimpanan (*abuse*) dan hilangnya isolasi kepemilikan objek.

### Bagian O — Refleksi Mahasiswa
1. **Mengapa praktik inti sengaja dapat digunakan tanpa backend?**
   Agar fokus pembelajaran tertuju pada integrasi perangkat keras, runtime permission, dan persistensi lokal tanpa bergantung pada ketersediaan server, login, atau konfigurasi database.
2. **Bagaimana perbedaan runtime permission dan Storage RLS?**
   Runtime permission adalah izin di sisi sistem operasi perangkat (Android/iOS) untuk mengakses sensor/lokasi/kamera, sedangkan Storage RLS (Row Level Security) adalah aturan otorisasi di sisi server backend untuk menentukan siapa yang boleh membaca/menulis objek pada bucket.
3. **Mengapa menyimpan foto langsung di `SharedPreferences` bukan pendekatan yang baik?**
   `SharedPreferences` dirancang untuk pasangan key-value ringan (string/angka/konfigurasi kecil), bukan file biner besar. Menyimpan gambar (misalnya base64) di sana memboroskan memori, memperlambat baca-tulis, dan berisiko melebihi batas ukuran penyimpanan preferensi.
4. **Bagaimana aplikasi memberi kebebasan pengguna ketika akses GPS ditolak?**
   Aplikasi tidak crash dan tidak memblokir form; pengguna tetap menerima pesan yang jelas, opsi menuju Settings bila perlu, dan tetap dapat mengisi nama kos, memilih foto, serta menyimpan draft lokal.
5. **Risiko apa yang muncul apabila lokasi/foto pengguna dipublikasikan tanpa konfirmasi?**
   Kebocoran privasi (lokasi rumah/posisi pribadi pengguna, metadata atau objek sensitif di foto), terutama jika disimpan di public bucket yang URL-nya dapat diakses siapa saja.

---

## Daftar Bukti Pengumpulan (Bagian L)
- [ ] Screenshot halaman aplikasi dalam mode lokal.
- [ ] Screenshot foto yang ditampilkan dari kamera atau galeri.
- [ ] Screenshot lokasi berhasil atau pesan GPS ketika ditolak/nonaktif.
- [ ] Screenshot hasil pemulihan draft setelah aplikasi ditutup/dibuka.
- [ ] Screenshot minimal tiga skenario negatif.
- [ ] *(Opsional)* Screenshot object Storage Supabase atau pembacaan sensor.
- [x] URL repository GitHub: `https://github.com/rafaelfirzallah-30/Kos-finder-DEVIVE-DEMO10.git`
