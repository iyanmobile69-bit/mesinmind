// Algoritma spaced repetition SM-2 (SuperMemo 2) dengan penyesuaian rating
// 4 tombol: Lupa / Sulit / Bagus / Mudah.
//
// Dasar SM-2:
//   EF' = EF + (0.1 - (5-q) * (0.08 + (5-q) * 0.02)), minimum 1.3
//   q < 3  -> ulangi besok, reps direset
//   q >= 3 -> interval: 1, 6, lalu interval_sebelumnya * EF
// Penyesuaian kecil: tombol "Sulit" memperlambat pertumbuhan interval,
// tombol "Mudah" mempercepatnya, agar keempat tombol terasa berbeda.
import '../models/progress_models.dart';

/// Penilaian pengguna atas sebuah kartu.
enum Rating { forgot, hard, good, easy }

/// Bobot kualitas (q) SM-2 untuk tiap tombol.
int qualityOf(Rating r) {
  switch (r) {
    case Rating.forgot:
      return 1;
    case Rating.hard:
      return 3;
    case Rating.good:
      return 4;
    case Rating.easy:
      return 5;
  }
}

/// Label tombol dalam bahasa Indonesia.
String ratingLabel(Rating r) {
  switch (r) {
    case Rating.forgot:
      return 'Lupa';
    case Rating.hard:
      return 'Sulit';
    case Rating.good:
      return 'Bagus';
    case Rating.easy:
      return 'Mudah';
  }
}

/// Interval maksimum (hari) agar tidak "hilang" terlalu lama.
const int kMaxIntervalDays = 365;

/// Hitung status baru sebuah kartu setelah dinilai.
///
/// [state] status sebelum penilaian, [rating] tombol yang ditekan,
/// [now] waktu penilaian (untuk menghitung tanggal jatuh tempo).
ReviewState applySm2(ReviewState state, Rating rating, DateTime now) {
  final q = qualityOf(rating);
  final prev = state.intervalDays;

  int interval;
  int reps;
  int lapses = state.lapses;

  if (q < 3) {
    // Lupa: kartu harus diulang besok dan hitungan sukses direset.
    interval = 1;
    reps = 0;
    lapses += 1;
  } else {
    reps = state.reps + 1;
    if (reps == 1) {
      interval = q == 5 ? 3 : (q == 4 ? 2 : 1);
    } else if (reps == 2) {
      interval = q == 5 ? 8 : (q == 4 ? 6 : 3);
    } else {
      final factor = q == 5 ? 1.15 : (q == 4 ? 1.0 : 0.8);
      interval = (prev * state.ease * factor).round();
      if (interval <= prev) interval = prev + 1; // selalu maju
    }
  }

  if (interval < 1) interval = 1;
  if (interval > kMaxIntervalDays) interval = kMaxIntervalDays;

  // Update faktor kemudahan (EF) sesuai rumus SM-2.
  final delta = 0.1 - (5 - q) * (0.08 + (5 - q) * 0.02);
  var ease = state.ease + delta;
  if (ease < 1.3) ease = 1.3;
  if (ease > 3.0) ease = 3.0;

  final today = DateTime(now.year, now.month, now.day);
  return ReviewState(
    ease: double.parse(ease.toStringAsFixed(2)),
    intervalDays: interval,
    reps: reps,
    lapses: lapses,
    due: today.add(Duration(days: interval)),
    lastReviewed: now,
  );
}
