// Seluruh data yang bisa berubah: progres, catatan, kartu buatan user, preferensi.
// Disimpan sebagai satu file JSON di penyimpanan aplikasi -> mudah di-backup.
import 'content_models.dart';
import 'progress_models.dart';
import 'settings_models.dart';

export 'content_models.dart';
export 'progress_models.dart';
export 'settings_models.dart';

/// Root objek yang disimpan lokal dan di-export/import sebagai file backup.
class AppData {
  final int version;
  final Map<String, ReviewState> reviews; // key: cardId
  final List<Note> notes;
  final List<Map<String, dynamic>> customCards; // {subjectId, front, back, tags}
  final List<Map<String, dynamic>> customQuizzes; // {subjectId, ...}
  final List<QuizResult> results;
  final List<FeynmanEntry> feynmanEntries;
  final List<String> bookmarks; // id rumus yang di-bookmark
  final AppSettings settings;
  final StreakData streak;

  const AppData({
    this.version = 1,
    this.reviews = const {},
    this.notes = const [],
    this.customCards = const [],
    this.customQuizzes = const [],
    this.results = const [],
    this.feynmanEntries = const [],
    this.bookmarks = const [],
    this.settings = const AppSettings(),
    this.streak = const StreakData(),
  });

  AppData copyWith({
    Map<String, ReviewState>? reviews,
    List<Note>? notes,
    List<Map<String, dynamic>>? customCards,
    List<Map<String, dynamic>>? customQuizzes,
    List<QuizResult>? results,
    List<FeynmanEntry>? feynmanEntries,
    List<String>? bookmarks,
    AppSettings? settings,
    StreakData? streak,
  }) =>
      AppData(
        version: version,
        reviews: reviews ?? this.reviews,
        notes: notes ?? this.notes,
        customCards: customCards ?? this.customCards,
        customQuizzes: customQuizzes ?? this.customQuizzes,
        results: results ?? this.results,
        feynmanEntries: feynmanEntries ?? this.feynmanEntries,
        bookmarks: bookmarks ?? this.bookmarks,
        settings: settings ?? this.settings,
        streak: streak ?? this.streak,
      );

  Map<String, dynamic> toJson() => {
        'version': version,
        'reviews': reviews.map((k, v) => MapEntry(k, v.toJson())),
        'notes': notes.map((e) => e.toJson()).toList(),
        'customCards': customCards,
        'customQuizzes': customQuizzes,
        'results': results.map((e) => e.toJson()).toList(),
        'feynmanEntries': feynmanEntries.map((e) => e.toJson()).toList(),
        'bookmarks': bookmarks,
        'settings': settings.toJson(),
        'streak': streak.toJson(),
      };

  factory AppData.fromJson(Map<String, dynamic> j) => AppData(
        version: (j['version'] as num?)?.toInt() ?? 1,
        reviews: (((j['reviews'] as Map?) ?? const {}) as Map).map((k, v) =>
            MapEntry(k as String,
                ReviewState.fromJson(Map<String, dynamic>.from(v as Map)))),
        notes: ((j['notes'] as List?) ?? const [])
            .map((e) => Note.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        customCards: ((j['customCards'] as List?) ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
        customQuizzes: ((j['customQuizzes'] as List?) ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
        results: ((j['results'] as List?) ?? const [])
            .map((e) => QuizResult.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        feynmanEntries: ((j['feynmanEntries'] as List?) ?? const [])
            .map((e) =>
                FeynmanEntry.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        bookmarks: ((j['bookmarks'] as List?) ?? const []).cast<String>(),
        settings: AppSettings.fromJson(
            Map<String, dynamic>.from((j['settings'] as Map?) ?? const {})),
        streak: StreakData.fromJson(
            Map<String, dynamic>.from((j['streak'] as Map?) ?? const {})),
      );
}

/// Konversi kartu buatan user (Map tersimpan) -> objek [Card].
Card customCardFromMap(Map<String, dynamic> m, int index) => Card(
      id: 'usr-c-$index',
      subjectId: (m['subjectId'] ?? '') as String,
      front: (m['front'] ?? '') as String,
      back: (m['back'] ?? '') as String,
      tags: ((m['tags'] as List?) ?? const ['kartu-saya']).cast<String>(),
    );

/// Konversi soal buatan user (Map tersimpan) -> objek [Quiz].
Quiz customQuizFromMap(Map<String, dynamic> m, int index) => Quiz(
      id: 'usr-q-$index',
      subjectId: (m['subjectId'] ?? '') as String,
      type: (m['type'] == 'short')
          ? QuizType.shortAnswer
          : QuizType.multipleChoice,
      chapter: (m['chapter'] ?? 'Kartu saya') as String,
      question: (m['question'] ?? '') as String,
      options: ((m['options'] as List?) ?? const []).cast<String>(),
      answerIndex: (m['answer'] as num?)?.toInt() ?? -1,
      answerText: (m['answerText'] ?? '') as String,
      accept: ((m['accept'] as List?) ?? const []).cast<String>(),
      explanation: (m['explanation'] ?? '') as String,
    );
