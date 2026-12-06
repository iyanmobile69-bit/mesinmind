// Uji penyimpanan data: serialisasi, deserialisasi, dan nilai default.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mesinmind/models/app_data.dart';

void main() {
  test('AppData kosong menghasilkan JSON yang bisa dibaca kembali', () {
    const data = AppData();
    final json = jsonEncode(data.toJson());
    final back = AppData.fromJson(jsonDecode(json) as Map<String, dynamic>);
    expect(back.version, 1);
    expect(back.reviews, isEmpty);
    expect(back.settings.fontScale, 1.0);
    expect(back.settings.reminderHour, 19);
    expect(back.streak.count, 0);
  });

  test('ReviewState dan hasil kuis bertahan setelah round-trip', () {
    final now = DateTime(2026, 2, 10, 7, 15);
    final data = AppData(
      reviews: {
        'st-c01': ReviewState(
          ease: 2.36,
          intervalDays: 6,
          reps: 2,
          lapses: 1,
          due: DateTime(2026, 2, 16),
          lastReviewed: now,
        ),
      },
      results: [
        QuizResult(
          at: now,
          subjectId: 'statika',
          mode: 'bab',
          correct: 8,
          total: 10,
        ),
      ],
      notes: [
        Note(
          id: 'note-1',
          subjectId: 'statika',
          topic: 'Tumpuan',
          text: 'Rol hanya 1 reaksi.',
          updatedAt: now,
        ),
      ],
      bookmarks: ['st-f01'],
    );

    final back = AppData.fromJson(
      jsonDecode(jsonEncode(data.toJson())) as Map<String, dynamic>,
    );

    expect(back.reviews['st-c01']!.intervalDays, 6);
    expect(back.reviews['st-c01']!.ease, closeTo(2.36, 0.001));
    expect(back.reviews['st-c01']!.due, DateTime(2026, 2, 16));
    expect(back.results.single.correct, 8);
    expect(back.results.single.accuracy, closeTo(0.8, 0.0001));
    expect(back.notes.single.topic, 'Tumpuan');
    expect(back.bookmarks, contains('st-f01'));
  });

  test('kartu dan soal buatan user dikonversi dengan id yang stabil', () {
    final card = customCardFromMap({
      'subjectId': 'statika',
      'front': 'Apa itu momen?',
      'back': 'F kali lengan.',
    }, 3);
    expect(card.id, 'usr-c-3');
    expect(card.tags, contains('kartu-saya'));

    final quiz = customQuizFromMap({
      'subjectId': 'statika',
      'question': 'Berapa 2+2?',
      'options': ['3', '4'],
      'answer': 1,
      'explanation': 'Dua ditambah dua sama dengan empat.',
    }, 0);
    expect(quiz.id, 'usr-q-0');
    expect(quiz.answerIndex, 1);
    expect(quiz.type, QuizType.multipleChoice);
  });

  test('pengaturan baru tersimpan lewat copyWith', () {
    const s = AppSettings();
    final updated = s.copyWith(themeMode: 'dark', fontScale: 1.2, reminderEnabled: true);
    expect(updated.themeMode, 'dark');
    expect(updated.fontScale, 1.2);
    expect(updated.reminderEnabled, isTrue);
    expect(updated.reminderHour, 19); // nilai lama dipertahankan
  });
}
