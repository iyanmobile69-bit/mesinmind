// Model data konten yang dibaca dari assets/data/*.json (read-only).
import 'study_models.dart';

export 'study_models.dart';

/// Satu mata kuliah beserta seluruh kontennya.
class Subject {
  final String id;
  final String name;
  final String code;
  final String description;
  final List<Card> cards;
  final List<Quiz> quizzes;
  final List<Formula> formulas;
  final List<UnitRef> units;
  final List<FeynmanPrompt> feynman;
  final List<WorkedProblem> worked;

  const Subject({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.cards,
    required this.quizzes,
    required this.formulas,
    required this.units,
    required this.feynman,
    required this.worked,
  });

  factory Subject.fromJson(Map<String, dynamic> j) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f) =>
        ((j[key] as List?) ?? const [])
            .map((e) => f(e as Map<String, dynamic>))
            .toList();
    final id = j['id'] as String;
    return Subject(
      id: id,
      name: j['name'] as String,
      code: (j['code'] ?? '') as String,
      description: (j['description'] ?? '') as String,
      cards: list('cards', (m) => Card.fromJson(m, id)),
      quizzes: list('quizzes', (m) => Quiz.fromJson(m, id)),
      formulas: list('formulas', (m) => Formula.fromJson(m, id)),
      units: list('units', (m) => UnitRef.fromJson(m)),
      feynman: list('feynman', (m) => FeynmanPrompt.fromJson(m, id)),
      worked: list('workedProblems', (m) => WorkedProblem.fromJson(m, id)),
    );
  }
}

/// Kartu flashcard. [front]/[back] boleh berisi rumus LaTeX di antara `$...$`.
class Card {
  final String id;
  final String subjectId;
  final String front;
  final String back;
  final List<String> tags;
  final bool needsVerify; // true = ditandai "perlu verifikasi"

  const Card({
    required this.id,
    required this.subjectId,
    required this.front,
    required this.back,
    this.tags = const [],
    this.needsVerify = false,
  });

  factory Card.fromJson(Map<String, dynamic> j, String subjectId) => Card(
        id: j['id'] as String,
        subjectId: subjectId,
        front: j['front'] as String,
        back: j['back'] as String,
        tags: ((j['tags'] as List?) ?? const []).cast<String>(),
        needsVerify: (j['verify'] ?? false) as bool,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'front': front,
        'back': back,
        'tags': tags,
        'verify': needsVerify,
      };
}

/// Jenis soal kuis.
enum QuizType { multipleChoice, shortAnswer }

/// Satu soal kuis: pilihan ganda atau isian singkat, selalu dengan pembahasan.
class Quiz {
  final String id;
  final String subjectId;
  final QuizType type;
  final String chapter; // untuk mode "per bab"
  final String question;
  final List<String> options; // kosong untuk isian singkat
  final int answerIndex; // indeks jawaban benar (pilihan ganda)
  final String answerText; // jawaban acuan (isian singkat)
  final List<String> accept; // variasi jawaban yang diterima
  final String explanation; // pembahasan
  final bool needsVerify;

  const Quiz({
    required this.id,
    required this.subjectId,
    required this.type,
    required this.chapter,
    required this.question,
    this.options = const [],
    this.answerIndex = -1,
    this.answerText = '',
    this.accept = const [],
    this.explanation = '',
    this.needsVerify = false,
  });

  factory Quiz.fromJson(Map<String, dynamic> j, String subjectId) => Quiz(
        id: j['id'] as String,
        subjectId: subjectId,
        type: (j['type'] == 'short')
            ? QuizType.shortAnswer
            : QuizType.multipleChoice,
        chapter: (j['chapter'] ?? 'Umum') as String,
        question: j['question'] as String,
        options: ((j['options'] as List?) ?? const []).cast<String>(),
        answerIndex: (j['answer'] ?? -1) as int,
        answerText: (j['answerText'] ?? '') as String,
        accept: ((j['accept'] as List?) ?? const []).cast<String>(),
        explanation: (j['explanation'] ?? '') as String,
        needsVerify: (j['verify'] ?? false) as bool,
      );

  /// Cek jawaban isian singkat; toleran huruf besar/kecil, spasi, koma desimal.
  bool checkShortAnswer(String input) {
    String norm(String s) => s
        .toLowerCase()
        .replaceAll(',', '.')
        .replaceAll(RegExp(r'[^a-z0-9.\-+*/ ]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final target = norm(input);
    if (target.isEmpty) return false;
    final pool = [answerText, ...accept].map(norm).toList();
    return pool.contains(target);
  }
}
