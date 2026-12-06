# Panduan Menambah / Mengubah Materi (tanpa menyentuh kode)

Semua materi ada di folder **`assets/data/`** dalam bentuk file JSON. Satu file = satu
mata kuliah. Setelah mengubah materi, **tidak perlu** mengubah kode Dart sama sekali.

> Tips: buka file JSON dengan **Notepad++ / VS Code / Notepad** biasa. Jangan memakai
> Word (bisa merusak format). Simpan tetap dengan encoding **UTF-8**.

---

## 1. Menambah kartu flashcard pada mata kuliah yang sudah ada

Buka misalnya `assets/data/statika.json`, cari bagian `"cards": [`, lalu tambahkan satu
baris baru (jangan lupa **koma** di baris sebelumnya):

```json
{
  "id": "st-c27",
  "front": "Apa bunyi hukum Hooke untuk pegas?",
  "back": "Gaya pegas sebanding dengan perpanjangan: $F = k x$, dengan k dalam N/m.",
  "tags": ["rumus"]
}
```

Aturan penting:

| Aturan | Penjelasan |
|---|---|
| `id` harus **unik** di seluruh aplikasi | Saran: `<kodeMataKuliah>-c<nn>` |
| `front` dan `back` tidak boleh kosong | |
| Rumus ditulis di antara tanda **dollar** | `$F = m a$` akan dirender rapi |
| `tags` bebas | contoh `"rumus"`, `"konsep"`, `"data"`, `"trik"` |
| `"verify": true` | tambahkan bila materi **perlu diverifikasi**; aplikasi menampilkan label kuning |

## 2. Menambah soal kuis

Pada bagian `"quizzes": [`, tambahkan salah satu bentuk berikut.

**Pilihan ganda** (`answer` = indeks jawaban benar, dimulai dari 0):

```json
{
  "id": "st-q11",
  "type": "mc",
  "chapter": "Gesekan",
  "question": "Berapa gaya normal balok 10 kg di lantai datar?",
  "options": ["98,1 N", "10 N", "981 N", "0 N"],
  "answer": 0,
  "explanation": "N = m g = 10 x 9,81 = 98,1 N."
}
```

**Isian singkat** (`answerText` = jawaban acuan, `accept` = variasi yang juga diterima):

```json
{
  "id": "st-q12",
  "type": "short",
  "chapter": "Gesekan",
  "question": "Berapa gaya gesek statis maksimum bila μs = 0,4 dan N = 100 N?",
  "answerText": "40",
  "accept": ["40 N"],
  "explanation": "fs,max = μs N = 0,4 x 100 = 40 N."
}
```

Pencocokan jawaban isian singkat otomatis mengabaikan huruf besar/kecil, spasi berlebih,
dan menganggap **koma sama dengan titik** desimal (12,5 = 12.5).

## 3. Menambah rumus (lembar rumus)

Pada bagian `"formulas": [`. `latex` memakai subset LaTeX:

```json
{
  "id": "st-f10",
  "name": "Gaya normal di lantai datar",
  "latex": "N = m g",
  "description": "Berlaku bila tidak ada gaya vertikal lain.",
  "units": "N"
}
```

Perintah yang didukung: `\\frac{a}{b}`, `\\sqrt{x}`, `x^{2}`, `x_{1}`, huruf Yunani
(`\\sigma`, `\\omega`, `\\Delta`, ...), `\\sum`, `\\int`, `\\cdot`, `\\times`, `\\le`,
`\\ge`, `\\approx`, `\\bar{x}`, `\\vec{F}`, `\\text{...}`, `\\left( \\right)`.
Tulis `\\` (dua backslash) di JSON untuk satu backslash LaTeX.

## 4. Menambah daftar satuan SI

Pada bagian `"units": [`:

```json
{ "quantity": "Kekakuan pegas", "symbol": "k", "unit": "N/m", "note": "bukan N/mm" }
```

## 5. Menambah prompt mode Feynman

Pada bagian `"feynman": [`:

```json
{
  "id": "st-fe03",
  "concept": "Jelaskan mengapa resultan gaya nol belum tentu benda diam.",
  "reference": "Resultan nol berarti percepatan nol, sehingga benda bisa tetap diam ATAU bergerak lurus dengan kecepatan tetap (Hukum I Newton)."
}
```

## 6. Menambah soal hitungan bertahap

Pada bagian `"workedProblems": [`. Langkah selalu berurutan: Diketahui, Ditanya, Rumus,
Substitusi, Jawaban.

```json
{
  "id": "st-w03",
  "title": "Reaksi tumpuan kantilever",
  "problem": "Kantilever 2 m dengan beban 5 kN di ujung bebas. Hitung momen jepitnya.",
  "steps": [
    { "label": "Diketahui", "text": "$L = 2$ m, $P = 5$ kN di ujung." },
    { "label": "Ditanya", "text": "Momen di tumpuan jepit." },
    { "label": "Rumus", "text": "$M = P L$." },
    { "label": "Substitusi", "text": "$M = 5 \\times 2 = 10$ kN·m." },
    { "label": "Jawaban", "text": "$M = 10$ kN·m (menahan putaran)." }
  ],
  "note": "Tanda momen negatif bila arah putaran disepakati sebaliknya."
}
```

## 7. Menambah mata kuliah baru

1. Buat file baru di `assets/data/`, misalnya `material-komposit.json`, dengan kerangka:

   ```json
   {
     "id": "komposit",
     "name": "Material Komposit",
     "code": "KOMP",
     "description": "Serat, matriks, laminat, dan kriteria kegagalan.",
     "cards": [ ... ],
     "quizzes": [ ... ],
     "formulas": [ ... ],
     "units": [ ... ],
     "feynman": [ ... ],
     "workedProblems": [ ... ]
   }
   ```

   Bagian yang belum ada isinya boleh dikosongkan: `"cards": []`.

2. Daftarkan file tersebut di `assets/data/index.json`:

   ```json
   { "file": "material-komposit.json" }
   ```

3. Pastikan `id` semua kartu/soal di file baru unik (mis. awalan `km-`).

## 8. Memeriksa hasil perubahan

**Cara cepat (tanpa Flutter)**: buka file JSON di VS Code; kesalahan format akan ditandai.
Penyebab paling sering: **koma berlebih** sebelum `]` atau `}`.

**Cara aman (butuh Flutter)**: dari folder proyek jalankan

```
flutter test
```

Uji `test/content_test.dart` akan memberi tahu file mana yang bermasalah dan apa yang
kurang (misalnya "Statika: kartu kurang" bila jumlah kartu di bawah 25).

Setelah materi diperbarui, build ulang APK:

```
flutter build apk --release
```

atau jalankan ulang workflow GitHub Actions (bagian **Cara A** di `BUILD_APK.md`).

> Catatan: materi baru **tidak** otomatis masuk ke instalasi aplikasi di HP. APK harus
> di-build ulang lalu dipasang lagi. Progres belajar Anda tetap aman karena tersimpan
> terpisah; namun untuk keamanan, lakukan **Ekspor backup** dari Pengaturan sebelum
> memasang APK baru.

## 9. Standar penulisan konten yang dipakai di aplikasi ini

- Bahasa Indonesia; istilah teknik Inggris ditulis dalam kurung bila umum, mis.
  "kekuatan luluh (yield strength)".
- Satu kartu = satu ide. Sisi depan berupa pertanyaan singkat, sisi belakang maksimal
  ± 3 kalimat.
- Selalu sertakan satuan pada hasil hitungan.
- Tandai `"verify": true` untuk materi yang belum 100% yakin atau nilainya bergantung
  standar/buku tertentu.

