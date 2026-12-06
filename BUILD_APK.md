# Panduan Build APK MesinMind (untuk pemula)

Ada **dua cara**. Cara A tidak perlu memasang apa pun di komputer (paling mudah).
Cara B membangun APK di komputer sendiri.

---

## Cara A - Build otomatis di GitHub (tanpa install apa pun)

Cocok kalau Anda tidak ingin memasang alat pengembang. Hasil: file APK yang tinggal
diunduh dan dipasang.

### A1. Buat akun GitHub (gratis)

1. Buka https://github.com dan daftar (kalau belum punya akun).

### A2. Unggah proyek ini ke repository baru

1. Di GitHub klik tombol **+** (kanan atas) -> **New repository**.
2. Isi nama: `mesinmind`. Pilih **Private** (boleh juga Public). Klik **Create repository**.
3. Pada halaman repository, klik **uploading an existing file**.
4. Buka folder `mesinmind` di komputer, lalu **seret seluruh isi folder** ke halaman
   GitHub tersebut (semua file dan subfolder: `lib`, `assets`, `test`, `scripts`,
   `.github`, `pubspec.yaml`, dan seterusnya).

   > Penting: folder `.github` harus ikut terunggah karena berisi resep build otomatis.
   > Di Windows, aktifkan dulu "Hidden items" di tab View agar folder `.github` terlihat.
5. Klik **Commit changes**.

### A3. Jalankan build

1. Buka tab **Actions** di repository.
2. Pilih **Build APK MesinMind** di kiri, klik **Run workflow** -> **Run workflow**.
3. Tunggu ±10-12 menit (build pertama lebih lama karena mengunduh Flutter).
4. Setelah tanda centang hijau muncul, klik hasil build tersebut, lalu di bagian
   **Artifacts** klik **mesinmind-apk** untuk mengunduh.
5. Ekstrak file zip hasil unduhan; di dalamnya ada **`app-release.apk`**.

Selesai. Lanjut ke bagian **Memasang APK**.

---

## Cara B - Build di komputer sendiri (Windows)

Butuh waktu setup sekali saja (±1 jam, sebagian besar untuk mengunduh).

### B1. Pasang alat yang diperlukan

1. **Flutter SDK**
   - Unduh dari https://docs.flutter.dev/get-started/install/windows
   - Ekstrak ke folder sederhana, misalnya `C:\src\flutter` (jangan di Program Files).
   - Tambahkan `C:\src\flutter\bin` ke **Path**:
     Start -> ketik "environment" -> **Edit the system environment variables** ->
     **Environment Variables** -> pada "User variables" pilih **Path** -> **Edit** ->
     **New** -> tempel `C:\src\flutter\bin` -> OK semua.
2. **Android Studio** (membawa Android SDK, Gradle, dan JDK yang dibutuhkan)
   - Unduh dari https://developer.android.com/studio
   - Saat instalasi, biarkan semua opsi default tercentang (termasuk Android SDK).
   - Setelah terbuka, jalankan **More Actions -> SDK Manager** -> pastikan
     **Android SDK Platform 34/35** dan **Android SDK Build-Tools** terpasang.
3. **Cek semuanya**
   - Buka **Command Prompt** atau **PowerShell** baru, jalankan:

     ```
     flutter doctor
     ```

   - Pastikan baris Flutter, Android toolchain, dan Android Studio berwarna centang.
     Kalau ada tanda silang, jalankan perintah yang disarankan di bawah pesan tersebut
     (biasanya `flutter doctor --android-licenses`, jawab `y` semua).

> Catatan: aplikasi ini memakai plugin notifikasi yang memerlukan **Java 17**. JDK bawaan
> Android Studio sudah 17 atau lebih baru, jadi tidak perlu memasang Java terpisah.

### B2. Siapkan folder Android untuk proyek

Folder `android/` (pengaturan Gradle, ikon, manifest) **belum** disertakan dalam paket ini
karena berisi banyak file besar yang harus dihasilkan oleh Flutter. Buat dengan perintah
berikut (tanpa mengubah kode aplikasi):

```
cd C:\Users\iyant\.cline\data\workspaces\chat\mesinmind
flutter create --platforms=android --org com.mesinmind --project-name mesinmind scaffold
xcopy /E /I scaffold\android android
copy scaffold\.metadata .metadata
```

> Ganti path di baris `cd` sesuai tempat folder `mesinmind` Anda.

### B3. Tambal konfigurasi Android

Aplikasi memakai notifikasi lokal, yang pada Android membutuhkan pengaturan tambahan.
Jalankan skrip yang sudah disiapkan (butuh Python; kalau belum ada, unduh dari
https://www.python.org/downloads/ dan centang "Add python.exe to PATH" saat instalasi):

```
python scripts\patch_android.py
```

Skrip ini melakukan tiga hal dan mencetak `[OK]` bila berhasil:

1. Menyalin `android_platform\AndroidManifest.xml` ke `android\app\src\main\`.
2. Mengaktifkan *core library desugaring* pada `android/app/build.gradle(.kts)`.
3. Menaikkan `minSdk` menjadi 23.

### B4. Ambil dependency

```
flutter pub get
```

### B5. (Opsional tapi disarankan) jalankan uji otomatis

```
flutter test
```

Semua uji harus lulus (`All tests passed!`). Uji `content_test.dart` juga memastikan
semua file materi JSON valid dan jumlah kartu/soal memenuhi syarat.

### B6. Build APK

```
flutter build apk --release
```

Hasilnya ada di:

```
build\app\outputs\flutter-apk\app-release.apk
```

APK ini sudah ditandatangani dengan *debug key* bawaan, cukup untuk dipasang sendiri
dan dibagikan ke teman. Untuk mengunggah ke Play Store, Anda perlu *keystore* sendiri
(lihat bagian "Build APK untuk Play Store" di bawah).

### Opsi lebih kecil (hemat ukuran)

```
flutter build apk --release --split-per-abi
```

Menghasilkan tiga APK (arm64, armeabi-v7a, x86_64). Untuk HP Android tahun 2018 ke atas,
pakai **`app-arm64-v8a-release.apk`** - ukurannya jauh lebih kecil daripada satu APK
universal.

---

## Memasang APK di Android

1. Kirim `app-release.apk` ke HP (kabel USB, Google Drive, WhatsApp "Dokumen", atau
   email). Kalau lewat WhatsApp, unduh dulu filenya.
2. Buka file APK tersebut lewat aplikasi **Files** di HP.
3. Android akan menampilkan peringatan. Ketuk **Settings / Pengaturan**.
4. Aktifkan **"Install from unknown sources"** (Izinkan pemasangan dari sumber tidak
   dikenal) untuk aplikasi Files/drive yang Anda pakai membuka APK.
   - Android 8-13: Settings -> Apps -> Special access -> Install unknown apps ->
     pilih aplikasi yang dipakai -> aktifkan.
   - Android 14+: Settings -> Apps -> Special app access -> Install unknown apps.
5. Kembali ke APK, ketuk **Install** -> **Open**.
6. Saat pertama membuka aplikasi, izinkan **Notifikasi** jika ingin pengingat harian
   berfungsi.

### Kalau muncul "App not installed"

- Pastikan APK tidak diunduh sebagian (ukuran file harus beberapa MB, bukan 0 KB).
- Hapus versi lama aplikasi terlebih dahulu (apabila pernah memasang versi lain dengan
  tanda tangan berbeda).
- Pastikan Android 6.0 (API 23) atau lebih baru.


---

## Masalah umum saat build (dan solusinya)

| Gejala | Penyebab & solusi |
|---|---|
| `flutter: command not found` | Path Flutter belum masuk environment. Tutup lalu buka ulang terminal setelah mengedit Path. |
| `Android license status unknown` | Jalankan `flutter doctor --android-licenses`, jawab `y` untuk semua. |
| `Could not find com.android.tools:desugar_jdk_libs` | `flutter pub get` belum dijalankan atau `scripts\patch_android.py` belum dijalankan. Jalankan ulang keduanya. |
| `Dependency requires core library desugaring` | Sama seperti di atas - jalankan `python scripts\patch_android.py`. |
| `Execution failed for task ':app:processReleaseManifest'` | Manifest bawaan belum diganti. Salin `android_platform\AndroidManifest.xml` ke `android\app\src\main\AndroidManifest.xml`. |
| `Gradle task assembleRelease failed with exit code 1` + pesan `SDK location not found` | Buka proyek `android` sekali di Android Studio, atau jalankan `flutter config --android-sdk "C:\Users\<nama>\AppData\Local\Android\Sdk"`. |
| Build sangat lambat / gagal unduh | Build pertama mengunduh Gradle + dependency. Pastikan internet stabil, lalu ulangi `flutter build apk --release`. |
| Notifikasi tidak muncul di HP | Pengaturan Android -> Aplikasi -> MesinMind -> Notifikasi: izinkan; dan matikan optimasi baterai untuk MesinMind. |

Tips: bila muncul error aneh setelah mengubah kode, jalankan berurutan:

```
flutter clean
flutter pub get
flutter build apk --release
```

---

## Build APK untuk Play Store (opsional, lanjutan)

1. Buat keystore (sekali saja):

   ```
   keytool -genkey -v -keystore mesinmind.jks -keyalg RSA -keysize 2048 -validity 10000 -alias mesinmind
   ```

2. Buat file `android/key.properties`:

   ```
   storePassword=ISI_PASSWORD_ANDA
   keyPassword=ISI_PASSWORD_ANDA
   keyAlias=mesinmind
   storeFile=C:/path/ke-/mesinmind.jks
   ```

3. Tambahkan blok `signingConfigs` pada `android/app/build.gradle` sesuai dokumentasi
   resmi Flutter ("Build and release an Android app"), lalu build dengan:

   ```
   flutter build appbundle --release
   ```

   Hasil: `build\app\outputs\bundle\release\app-release.aab` untuk diunggah ke Play Console.

---

## Daftar pengujian

### Yang sudah diuji otomatis (bisa dijalankan ulang dengan `flutter test`)

- Seluruh **13 file materi** berhasil dibaca dan di-parse (JSON valid).
- Setiap mata kuliah: **≥ 25 kartu**, **≥ 10 soal**, punya lembar rumus, daftar satuan,
  minimal satu soal hitungan, dan minimal satu prompt Feynman.
- **338 kartu** dan **130 soal** terverifikasi; semua id unik.
- Setiap soal kuis punya **pembahasan**; indeks jawaban pilihan ganda selalu valid.
- Pencocokan jawaban isian singkat toleran terhadap koma/titik desimal dan spasi.
- Algoritma SM-2: interval awal, urutan reps, efek tombol Lupa, EF tidak di bawah 1,3,
  interval tidak melebihi 365 hari, kriteria "dikuasai" (interval ≥ 21 hari).
- Serialisasi/deserialisasi data progres, catatan, bookmark, hasil kuis, dan
  kartu/soal buatan pengguna (round-trip JSON).
- Validasi file JSON juga dijalankan terpisah dengan PowerShell `ConvertFrom-Json`
  (semua file: **0 error**).

### Yang belum teruji di mesin ini (perlu dicoba di HP/emulator)

Keterbatasan: lingkungan tempat proyek ini disusun **tidak memiliki Flutter/Android SDK**,
sehingga aplikasi belum pernah dikompilasi dan dijalankan di sini. Yang belum diverifikasi:

1. Kompilasi penuh (`flutter build apk`) - termasuk kesesuaian versi plugin
   (`flutter_local_notifications`, `file_picker`, `share_plus`, `path_provider`).
2. Tampilan visual semua layar dan perender rumus `MathText` di layar kecil/menengah.
3. Notifikasi pengingat harian benar-benar muncul pada jam yang diatur.
4. Ekspor backup lewat share sheet dan impor lewat pemilih file pada Android 13/14.
5. Perilaku navigasi bawah, tab mata kuliah, dan dialog saat aplikasi diputar ulang.

Jika ada error saat build, pesan error-nya biasanya menunjuk satu baris file; kirimkan
pesan tersebut untuk diperbaiki. Langkah paling aman adalah mencoba **Cara A (GitHub
Actions)** lebih dulu karena hasil build-nya persis sama dengan yang akan Anda pasang.

