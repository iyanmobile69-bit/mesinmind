// Model progres belajar yang disimpan lokal (bisa berubah karena aktivitas user).

/// Status spaced repetition satu kartu (algoritma SM-2).
class ReviewState {
  final double ease; // faktor kemudahan (EF), minimum 1.3
  final int intervalDays; // jarak ke ulangan berikutnya
  final int reps; // jumlah ulangan sukses berurutan
  final int lapses; // berapa kali lupa
  final DateTime due; // tanggal jatuh tempo
  final DateTime? lastReviewed;

  const ReviewState({
    required this.ease,
    required this.intervalDays,
    required this.reps,
    required this.lapses,
    required this.due,
    this.lastReviewed,
  });

  /// Status awal: kartu baru langsung dianggap jatuh tempo hari ini.
  factory ReviewState.fresh(DateTime now) => ReviewState(
        ease: 2.5,
        intervalDays: 0,
        reps: 0,
        lapses: 0,
        due: DateTime(now.year, now.month, now.day),
      );

  Map<String, dynamic> toJson() => {
        'ease': ease,
        'intervalDays': intervalDays,
        'reps': reps,
        'lapses': lapses,
        'due': due.toIso8601String(),
        'lastReviewed': lastReviewed?.toIso8601String(),
      };

  factory ReviewState.fromJson(Map<String, dynamic> j) => ReviewState(
        ease: (j['ease'] as num?)?.toDouble() ?? 2.5,
        intervalDays: (j['intervalDays'] as num?)?.toInt() ?? 0,
        reps: (j['reps'] as num?)?.toInt() ?? 0,
        lapses: (j['lapses'] as num?)?.toInt() ?? 0,
        due: DateTime.tryParse((j['due'] ?? '') as String) ?? DateTime(2000),
        lastReviewed: j['lastReviewed'] == null
            ? null
            : DateTime.tryParse(j['lastReviewed'] as String),
      );

  /// Sudah dikuasai bila interval >= 21 hari (kriteria ringkas & konsisten).
  bool get mastered => intervalDays >= 21;
}

/// Hasil satu sesi kuis (dipakai untuk akurasi & grafik).
class QuizResult {
  final DateTime at;
  final String subjectId;
  final String mode; // 'bab', 'campuran', 'ujian'
  final int correct;
  final int total;

  const QuizResult({
    required this.at,
    required this.subjectId,
    required this.mode,
    required this.correct,
    required this.total,
  });

  double get accuracy => total == 0 ? 0 : correct / total;

  Map<String, dynamic> toJson() => {
        'at': at.toIso8601String(),
        'subjectId': subjectId,
        'mode': mode,
        'correct': correct,
        'total': total,
      };

  factory QuizResult.fromJson(Map<String, dynamic> j) => QuizResult(
        at: DateTime.tryParse((j['at'] ?? '') as String) ?? DateTime(2000),
        subjectId: (j['subjectId'] ?? '') as String,
        mode: (j['mode'] ?? '') as String,
        correct: (j['correct'] as num?)?.toInt() ?? 0,
        total: (j['total'] as num?)?.toInt() ?? 0,
      );
}

/// Catatan pribadi per topik (bisa per mata kuliah atau judul bebas).
class Note {
  final String id;
  final String subjectId;
  final String topic;
  final String text;
  final DateTime updatedAt;

  const Note({
    required this.id,
    required this.subjectId,
    required this.topic,
    required this.text,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'topic': topic,
        'text': text,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Note.fromJson(Map<String, dynamic> j) => Note(
        id: j['id'] as String,
        subjectId: (j['subjectId'] ?? '') as String,
        topic: (j['topic'] ?? '') as String,
        text: (j['text'] ?? '') as String,
        updatedAt:
            DateTime.tryParse((j['updatedAt'] ?? '') as String) ?? DateTime(2000),
      );
}

/// Jawaban pengguna pada mode Feynman (disimpan agar bisa dibandingkan lagi).
class FeynmanEntry {
  final String promptId;
  final String text;
  final DateTime at;

  const FeynmanEntry({
    required this.promptId,
    required this.text,
    required this.at,
  });

  Map<String, dynamic> toJson() => {
        'promptId': promptId,
        'text': text,
        'at': at.toIso8601String(),
      };

  factory FeynmanEntry.fromJson(Map<String, dynamic> j) => FeynmanEntry(
        promptId: (j['promptId'] ?? '') as String,
        text: (j['text'] ?? '') as String,
        at: DateTime.tryParse((j['at'] ?? '') as String) ?? DateTime(2000),
      );
}
