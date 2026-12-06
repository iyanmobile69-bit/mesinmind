// Uji algoritma SM-2 (spaced repetition).
import 'package:flutter_test/flutter_test.dart';
import 'package:mesinmind/models/progress_models.dart';
import 'package:mesinmind/srs/sm2.dart';

void main() {
  final now = DateTime(2026, 1, 1, 8, 30);

  test('kartu baru: Bagus memberi interval 2 hari dan EF tetap 2.5', () {
    final s = applySm2(ReviewState.fresh(now), Rating.good, now);
    expect(s.intervalDays, 2);
    expect(s.reps, 1);
    expect(s.ease, closeTo(2.5, 0.001));
    expect(s.due, DateTime(2026, 1, 3));
  });

  test('kartu baru: Mudah memberi interval lebih panjang dari Bagus', () {
    final easy = applySm2(ReviewState.fresh(now), Rating.easy, now);
    final good = applySm2(ReviewState.fresh(now), Rating.good, now);
    expect(easy.intervalDays, greaterThan(good.intervalDays));
    expect(easy.ease, greaterThan(2.5));
  });

  test('Lupa mereset reps, menambah lapses, dan jatuh tempo besok', () {
    final first = applySm2(ReviewState.fresh(now), Rating.good, now);
    final second = applySm2(first, Rating.good, now);
    final lapsed = applySm2(second, Rating.forgot, now);
    expect(lapsed.reps, 0);
    expect(lapsed.lapses, 1);
    expect(lapsed.intervalDays, 1);
    expect(lapsed.due, DateTime(2026, 1, 2));
    expect(lapsed.ease, lessThan(second.ease));
  });

  test('efisiensi EF tidak pernah di bawah 1.3', () {
    var s = ReviewState.fresh(now);
    for (var i = 0; i < 20; i++) {
      s = applySm2(s, Rating.forgot, now);
    }
    expect(s.ease, greaterThanOrEqualTo(1.3));
  });

  test('interval selalu maju dan dibatasi maksimum', () {
    var s = ReviewState.fresh(now);
    for (var i = 0; i < 40; i++) {
      s = applySm2(s, Rating.easy, now);
      expect(s.intervalDays, lessThanOrEqualTo(365));
    }
    expect(s.intervalDays, 365);
  });

  test('kartu dengan interval >= 21 hari dianggap dikuasai', () {
    final state = ReviewState(
      ease: 2.5,
      intervalDays: 21,
      reps: 3,
      lapses: 0,
      due: DateTime(2026, 3, 1),
    );
    expect(state.mastered, isTrue);
  });
}
