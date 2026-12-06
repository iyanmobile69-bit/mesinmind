// Uji validitas seluruh file materi di assets/data.
// Menjamin: JSON bisa dibaca, jumlah minimal terpenuhi, id unik,
// jawaban pilihan ganda valid, dan setiap soal punya pembahasan.
import 'package:flutter_test/flutter_test.dart';
import 'package:mesinmind/data/content_loader.dart';
import 'package:mesinmind/models/content_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Subject> subjects;

  setUpAll(() async {
    subjects = await ContentLoader.loadAll();
  });

  test('semua file materi berhasil dimuat', () {
    expect(subjects.length, greaterThanOrEqualTo(13));
  });

  test('setiap mata kuliah punya minimal 25 kartu dan 10 soal kuis', () {
    for (final s in subjects) {
      expect(s.cards.length, greaterThanOrEqualTo(25),
          reason: '${s.name}: kartu kurang');
      expect(s.quizzes.length, greaterThanOrEqualTo(10),
          reason: '${s.name}: soal kuis kurang');
      expect(s.formulas.isNotEmpty, isTrue,
          reason: '${s.name}: lembar rumus kosong');
      expect(s.units.isNotEmpty, isTrue,
          reason: '${s.name}: daftar satuan kosong');
    }
  });

  test('id kartu dan soal unik di seluruh aplikasi', () {
    final cardIds = <String>{};
    final quizIds = <String>{};
    for (final s in subjects) {
      for (final c in s.cards) {
        expect(cardIds.add(c.id), isTrue, reason: 'id kartu ganda: ${c.id}');
      }
      for (final q in s.quizzes) {
        expect(quizIds.add(q.id), isTrue, reason: 'id soal ganda: ${q.id}');
      }
    }
  });

  test('setiap kartu punya sisi depan dan belakang yang terisi', () {
    for (final s in subjects) {
      for (final c in s.cards) {
        expect(c.front.trim().isNotEmpty, isTrue, reason: c.id);
        expect(c.back.trim().isNotEmpty, isTrue, reason: c.id);
      }
    }
  });

  test('soal pilihan ganda punya minimal 2 opsi dan indeks jawaban valid', () {
    for (final s in subjects) {
      for (final q in s.quizzes) {
        if (q.type == QuizType.multipleChoice) {
          expect(q.options.length, greaterThanOrEqualTo(2), reason: q.id);
          expect(q.answerIndex, inInclusiveRange(0, q.options.length - 1),
              reason: q.id);
        } else {
          expect(q.answerText.trim().isNotEmpty, isTrue, reason: q.id);
        }
        expect(q.explanation.trim().isNotEmpty, isTrue,
            reason: '${q.id}: tanpa pembahasan');
      }
    }
  });

  test('jawaban isian singkat menerima variasi koma/titik desimal', () {
    const q = Quiz(
      id: 'x',
      subjectId: 'y',
      type: QuizType.shortAnswer,
      chapter: 'uji',
      question: 'q',
      answerText: '12.5',
      accept: ['12,5'],
    );
    expect(q.checkShortAnswer('12,5'), isTrue);
    expect(q.checkShortAnswer(' 12.5 '), isTrue);
    expect(q.checkShortAnswer('12.6'), isFalse);
  });

  test('setiap mata kuliah punya minimal satu soal hitungan dan Feynman', () {
    for (final s in subjects) {
      expect(s.worked.isNotEmpty, isTrue, reason: '${s.name}: hitungan kosong');
      expect(s.feynman.isNotEmpty, isTrue, reason: '${s.name}: Feynman kosong');
    }
  });
}
