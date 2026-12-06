# MesinMind

Aplikasi Android offline untuk mahasiswa **Teknik Mesin S1**: menghafal rumus/istilah
(flashcard dengan spaced repetition), melatih pemahaman (kuis + pembahasan, latihan
hitungan bertahap, mode Feynman), dan memantau progres belajar per mata kuliah.

- **Offline-first**: semua fitur berjalan tanpa internet. Tidak ada login, tidak ada server.
- **Data lokal**: progres disimpan di file JSON dalam penyimpanan aplikasi.
- **13 mata kuliah** siap pakai (338 kartu, 130 soal kuis, 130+ rumus).

## Mengapa Flutter?

1. Satu perintah build (`flutter build apk`) menghasilkan APK siap pasang, tanpa perlu
   menyiapkan Android Studio secara manual atau mengurus WebView seperti pada
   React + Capacitor.
2. Semua fitur berjalan native dan offline; tidak ada jembatan JavaScript yang bisa
   bermasalah saat tidak ada internet.
3. Bisa dibangun **gratis di cloud** lewat GitHub Actions: unggah kode, unduh APK.

## Fitur

| Fitur | Status | Keterangan |
|---|---|---|
| Flashcard SM-2 (Lupa/Sulit/Bagus/Mudah) | selesai | kartu jatuh tempo muncul di "Review Hari Ini" |
| Kuis PG & isian singkat + pembahasan | selesai | mode per bab, acak campuran, mode ujian bertimer |
| Latihan soal hitungan bertahap | selesai | langkah dibuka satu per satu |
| Lembar rumus + satuan SI + bookmark | selesai | perender LaTeX bawaan (offline), bisa dicari |
| Mode Feynman | selesai | tulis penjelasan sendiri lalu bandingkan |
| Catatan per topik + kartu/soal sendiri | selesai | |
| Dashboard progres | selesai | streak, kartu dikuasai, akurasi, grafik 7/30 hari |
| Pengingat harian | selesai | notifikasi lokal, jam bisa diatur |
| Pencarian global, tema, ukuran font | selesai | |
| Backup/restore JSON | selesai | ekspor lewat share sheet, impor lewat pemilih file |

## Struktur folder

```
mesinmind/
├─ assets/data/            # SEMUA MATERI (JSON) - aman untuk diedit sendiri
│  ├─ index.json           # daftar file mata kuliah
│  └─ statika.json ...     # satu file per mata kuliah
├─ lib/
│  ├─ main.dart            # titik masuk
│  ├─ app.dart             # kerangka aplikasi + penyedia state
│  ├─ theme.dart           # tema terang/gelap + kartu & empty state
│  ├─ models/              # model data (konten, progres, pengaturan)
│  ├─ data/                # pemuat aset + penyimpanan JSON lokal
│  ├─ srs/sm2.dart         # algoritma spaced repetition SM-2
│  ├─ services/            # notifikasi lokal
│  ├─ state/app_state.dart # logika aplikasi (satu sumber kebenaran)
│  ├─ utils/dates.dart     # format tanggal Indonesia
│  ├─ widgets/             # MathText (perender rumus), grafik, komponen UI
│  └─ screens/             # layar aplikasi
├─ test/                   # uji otomatis (SM-2, model, validasi materi)
├─ android_platform/       # AndroidManifest.xml yang disalin ke android/
├─ scripts/patch_android.py# menambal Gradle (desugaring, minSdk)
└─ .github/workflows/      # build APK otomatis di GitHub
```

## Cara build APK

Lihat **`BUILD_APK.md`** (langkah demi langkah, termasuk opsi otomatis lewat GitHub
Actions sehingga cukup mengunduh APK).

## Cara menambah materi

Lihat **`PANDUAN_KONTEN.md`**. Singkatnya: tambahkan entri baru pada file JSON mata
kuliah (atau buat file JSON baru lalu daftarkan di `assets/data/index.json`), tanpa
menyentuh kode Dart.

## Uji otomatis

```bash
flutter test
```

- `test/sm2_test.dart` - perilaku algoritma SM-2 (interval, EF minimum, lupa, batas maksimum).
- `test/content_test.dart` - memuat **seluruh file materi**, memastikan JSON valid,
  minimal 25 kartu & 10 soal per mata kuliah, id unik, setiap soal punya pembahasan,
  jawaban pilihan ganda valid, tiap mata kuliah punya rumus, satuan, soal hitungan,
  dan prompt Feynman.
- `test/app_data_test.dart` - serialisasi data progres, catatan, backup, kartu/soal buatan
  pengguna.


## Keterbatasan yang perlu diketahui

1. **Konten awal ringkas** (26 kartu, 10 soal per mata kuliah) dan dibuat sebagai titik
   awal belajar, bukan pengganti buku ajar. Materi yang kurang yakin ditandai
   `"verify": true` sehingga muncul label **"perlu verifikasi"** di aplikasi.
2. `test/content_test.dart` memeriksa **struktur** data, bukan kebenaran rumus. Kebenaran
   fisika/teknik tidak dapat diuji otomatis; tetap periksa dengan buku/dosen.
3. Perender rumus (`MathText`) mendukung **subset LaTeX**: `\frac`, `\sqrt`, pangkat,
   indeks, huruf Yunani, `\sum`, `\int`, `\bar`, `\vec`, `\text`, `\left/\right`.
   Belum mendukung `\begin{matrix}` atau `\begin{cases}`.
4. Notifikasi memakai penjadwalan **inexact** (tanpa izin alarm eksak), sehingga jam
   pengingat bisa bergeser beberapa menit. Sebagian vendor Android (Xiaomi, Oppo, Vivo)
   membatasi notifikasi latar belakang kecuali aplikasi dikecualikan dari optimasi baterai.
5. Belum ada sinkronisasi antar perangkat; pindah HP dilakukan lewat ekspor/impor JSON.
6. Belum ada gambar/diagram pada kartu (hanya teks dan rumus).
7. "Topik terlemah" dihitung dari akurasi kuis **per mata kuliah** beserta daftar babnya,
   karena riwayat belum disimpan per butir soal.
8. Kartu **baru** dibatasi 20 per hari agar tidak membanjiri pengguna (kartu lama yang
   jatuh tempo tidak dibatasi; kuota dihitung dari kartu baru yang benar-benar sudah
   dipelajari hari itu, bukan dari jumlah kuis). Tombol "Latih kartu acak" juga dibatasi
   20 kartu. Ubah konstanta `kNewCardsPerDay` di `lib/state/app_state.dart` bila ingin
   berbeda.

## Ide pengembangan berikutnya

1. Riwayat jawaban per soal, sehingga analisis topik terlemah benar-benar per bab.
2. Dukungan LaTeX lebih lengkap (matriks, sistem persamaan) atau gambar SVG per rumus.
3. Mode "ujian resmi": 50 soal, pembobotan per mata kuliah, ringkasan hasil.
4. Statistik jangka panjang: heatmap kalender, kurva retensi, waktu belajar per hari.
5. Pengingat adaptif berdasarkan jam belajar yang paling konsisten.
6. Sinkronisasi opsional ke Google Drive pribadi untuk backup otomatis.
7. Widget layar utama Android yang menampilkan jumlah kartu jatuh tempo.
8. Dukungan iOS (`flutter build ipa`).
9. Latihan numerik dengan penilaian otomatis (cek angka sekaligus satuan).
10. Impor "paket materi" dari file JSON buatan teman/kampus.

## Riwayat versi

- **1.0.0** - rilis awal: 13 mata kuliah, flashcard SM-2, kuis, latihan hitungan,
  lembar rumus, Feynman, catatan, kartu/soal buatan sendiri, dashboard progres,
  pengingat harian, pencarian global, tema & ukuran font, backup/restore JSON.
