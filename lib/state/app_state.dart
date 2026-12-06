// Sumber kebenaran tunggal (single source of truth) untuk seluruh aplikasi.
// Semua perubahan data lewat sini, lalu otomatis disimpan ke file JSON.
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/content_loader.dart';
import '../data/storage.dart';
import '../models/app_data.dart';
import '../srs/sm2.dart';
import '../utils/dates.dart';

class AppState extends ChangeNotifier {
  List<Subject> subjects = const [];
  AppData data = const AppData();
  bool ready = false;
  String? error;

  final Map<String, Card> _cardIndex = {};
  final Map<String, Quiz> _quizIndex = {};

  /// Muat konten dari assets lalu progres dari penyimpanan lokal.
  Future<void> init() async {
    try {
      subjects = await ContentLoader.loadAll();
      data = await Storage.load();
      _rebuildIndex();
      ready = true;
    } catch (e) {
      error = e.toString();
      ready = true;
    }
    notifyListeners();
  }

  void _rebuildIndex() {
    _cardIndex
      ..clear()
      ..addEntries(allCards.map((c) => MapEntry(c.id, c)));
    _quizIndex
      ..clear()
      ..addEntries(allQuizzes.map((q) => MapEntry(q.id, q)));
  }

  // ---------------------------------------------------------------- konten
  Subject? subject(String id) {
    for (final s in subjects) {
      if (s.id == id) return s;
    }
    return null;
  }

  String subjectName(String id) => subject(id)?.name ?? 'Tanpa mata kuliah';

  /// Kartu buatan user (gabungan semua mata kuliah).
  List<Card> get customCards => [
        for (var i = 0; i < data.customCards.length; i++)
          customCardFromMap(data.customCards[i], i)
      ];

  List<Quiz> get customQuizzes => [
        for (var i = 0; i < data.customQuizzes.length; i++)
          customQuizFromMap(data.customQuizzes[i], i)
      ];

  /// Semua kartu: bawaan (assets) + buatan user.
  List<Card> get allCards =>
      [...subjects.expand((s) => s.cards), ...customCards];

  /// Semua soal kuis: bawaan + buatan user.
  List<Quiz> get allQuizzes =>
      [...subjects.expand((s) => s.quizzes), ...customQuizzes];

  List<Card> cardsOf(String subjectId) =>
      allCards.where((c) => c.subjectId == subjectId).toList();

  List<Quiz> quizzesOf(String subjectId) =>
      allQuizzes.where((q) => q.subjectId == subjectId).toList();

  Card? cardById(String id) => _cardIndex[id];
  Quiz? quizById(String id) => _quizIndex[id];

  List<Formula> formulasOf(String subjectId) =>
      subject(subjectId)?.formulas ?? const [];

  List<Formula> get allFormulas => subjects.expand((s) => s.formulas).toList();

  // ------------------------------------------------------- spaced repetition
  /// Status SRS sebuah kartu; kartu baru dianggap jatuh tempo hari ini.
  ReviewState reviewOf(String cardId) =>
      data.reviews[cardId] ?? ReviewState.fresh(DateTime.now());

  /// Jatuh tempo bila tanggalnya <= hari ini.
  bool isDue(Card c) => !reviewOf(c.id).due.isAfter(today());

  /// Batas kartu baru per hari agar tidak membanjiri pengguna (kartu baru = 338).
  static const int kNewCardsPerDay = 20;

  List<Card> dueCards({String? subjectId, int? limit}) {
    final inScope = allCards
        .where((c) => subjectId == null || c.subjectId == subjectId)
        .toList();

    // 1) Kartu yang sudah pernah dipelajari dan sudah jatuh tempo.
    final repeat = inScope
        .where((c) => data.reviews.containsKey(c.id))
        .where(isDue)
        .toList()
      ..sort((a, b) => reviewOf(a.id).due.compareTo(reviewOf(b.id).due));

    // 2) Kartu baru, dibatasi [kNewCardsPerDay] per hari.
    final fresh = inScope.where((c) => !data.reviews.containsKey(c.id)).toList();
    var newQuota = kNewCardsPerDay - _newCardsStudiedToday();
    if (newQuota < 0) newQuota = 0;

    final list = [...repeat, ...fresh.take(newQuota)];
    if (limit != null && list.length > limit) return list.sublist(0, limit);
    return list;
  }

  int dueCount({String? subjectId}) => dueCards(subjectId: subjectId).length;

  /// Perkiraan jumlah kartu baru yang sudah dipelajari hari ini
  /// (kartu dengan riwayat ulangan 0-1 kali dan terakhir diulang hari ini).
  int _newCardsStudiedToday() {
    final t = today();
    var count = 0;
    for (final r in data.reviews.values) {
      final last = r.lastReviewed;
      if (last != null && r.reps <= 1 && daysBetween(last, t) == 0) {
        count++;
      }
    }
    return count;
  }

  /// Nilai satu kartu, lalu simpan. Interval baru memakai SM-2.
  Future<void> rateCard(Card c, Rating rating) async {
    final next = applySm2(reviewOf(c.id), rating, DateTime.now());
    data = data.copyWith(reviews: {...data.reviews, c.id: next});
    await _touchToday();
    await _persist();
  }

  // ------------------------------------------------------------- aktivitas
  /// Tandai hari ini aktif (streak + grafik) lalu simpan.
  Future<void> _touchToday() async {
    final key = dayKey(DateTime.now());
    final s = data.streak;
    if (s.lastDay == key) {
      final act = Map<String, int>.from(s.activity);
      act[key] = (act[key] ?? 0) + 1;
      data = data.copyWith(streak: s.copyWith(activity: act));
      return;
    }
    final yesterday = dayKey(today().subtract(const Duration(days: 1)));
    final newCount = s.lastDay == yesterday ? s.count + 1 : 1;
    final days = [...s.studyDays, key];
    final trimmed = days.length > 400 ? days.sublist(days.length - 400) : days;
    final act = Map<String, int>.from(s.activity);
    act[key] = (act[key] ?? 0) + 1;
    data = data.copyWith(
      streak: s.copyWith(count: newCount, lastDay: key, studyDays: trimmed, activity: act),
    );
  }

  /// Catat aktivitas non-kartu (kuis, Feynman) agar streak tetap jalan.
  Future<void> markActivity() async {
    await _touchToday();
    await _persist();
  }

  Future<void> _persist() async {
    await Storage.save(data);
    notifyListeners();
  }

  // ------------------------------------------------------------ kuis & nilai
  Future<void> addQuizResult({
    required String subjectId,
    required String mode,
    required int correct,
    required int total,
  }) async {
    final r = QuizResult(
      at: DateTime.now(),
      subjectId: subjectId,
      mode: mode,
      correct: correct,
      total: total,
    );
    data = data.copyWith(results: [...data.results, r]);
    await _touchToday();
    await _persist();
  }

  List<QuizResult> resultsOf(String subjectId) =>
      data.results.where((r) => r.subjectId == subjectId).toList();

  /// Akurasi kuis sebuah mata kuliah (0..1). 0 bila belum ada data.
  double accuracyOf(String subjectId) {
    final rs = resultsOf(subjectId);
    if (rs.isEmpty) return 0;
    var c = 0, t = 0;
    for (final r in rs) {
      c += r.correct;
      t += r.total;
    }
    return t == 0 ? 0 : c / t;
  }

  // ---------------------------------------------------------------- catatan
  List<Note> notesOf(String subjectId) =>
      data.notes.where((n) => n.subjectId == subjectId).toList();

  Note? noteByTopic(String subjectId, String topic) {
    for (final n in data.notes) {
      if (n.subjectId == subjectId && n.topic == topic) return n;
    }
    return null;
  }

  /// Simpan/ubah catatan. Teks kosong akan menghapus catatan.
  Future<void> saveNote({
    required String subjectId,
    required String topic,
    required String text,
  }) async {
    final rest = data.notes
        .where((n) => !(n.subjectId == subjectId && n.topic == topic))
        .toList();
    if (text.trim().isNotEmpty) {
      rest.add(Note(
        id: 'note-$subjectId-$topic',
        subjectId: subjectId,
        topic: topic,
        text: text,
        updatedAt: DateTime.now(),
      ));
    }
    data = data.copyWith(notes: rest);
    await _persist();
  }

  // ----------------------------------------------------- konten buatan user
  Future<void> addCustomCard({
    required String subjectId,
    required String front,
    required String back,
  }) async {
    data = data.copyWith(customCards: [
      ...data.customCards,
      {'subjectId': subjectId, 'front': front, 'back': back, 'tags': ['kartu-saya']}
    ]);
    _rebuildIndex();
    await _persist();
  }

  Future<void> addCustomQuiz({
    required String subjectId,
    required String question,
    required List<String> options,
    required int answerIndex,
    required String explanation,
  }) async {
    data = data.copyWith(customQuizzes: [
      ...data.customQuizzes,
      {
        'subjectId': subjectId,
        'question': question,
        'options': options,
        'answer': answerIndex,
        'explanation': explanation,
        'type': 'mc',
        'chapter': 'Soal saya',
      }
    ]);
    _rebuildIndex();
    await _persist();
  }

  Future<void> deleteCustomCard(int index) async {
    final list = [...data.customCards]..removeAt(index);
    data = data.copyWith(customCards: list);
    _rebuildIndex();
    await _persist();
  }

  Future<void> deleteCustomQuiz(int index) async {
    final list = [...data.customQuizzes]..removeAt(index);
    data = data.copyWith(customQuizzes: list);
    _rebuildIndex();
    await _persist();
  }

  // ----------------------------------------------------------- mode Feynman
  FeynmanEntry? feynmanEntry(String promptId) {
    for (final e in data.feynmanEntries) {
      if (e.promptId == promptId) return e;
    }
    return null;
  }

  Future<void> saveFeynman(String promptId, String text) async {
    final rest =
        data.feynmanEntries.where((e) => e.promptId != promptId).toList();
    if (text.trim().isNotEmpty) {
      rest.add(FeynmanEntry(promptId: promptId, text: text, at: DateTime.now()));
    }
    data = data.copyWith(feynmanEntries: rest);
    await _touchToday();
    await _persist();
  }

  // ------------------------------------------------------------- bookmarks
  bool isBookmarked(String formulaId) => data.bookmarks.contains(formulaId);

  Future<void> toggleBookmark(String formulaId) async {
    final set = [...data.bookmarks];
    if (set.contains(formulaId)) {
      set.remove(formulaId);
    } else {
      set.add(formulaId);
    }
    data = data.copyWith(bookmarks: set);
    await _persist();
  }

  // -------------------------------------------------------------- preferensi
  Future<void> updateSettings(AppSettings s) async {
    data = data.copyWith(settings: s);
    await _persist();
  }

  // ----------------------------------------------------------- backup/restore
  /// Serialisasi seluruh data ke JSON rapi (untuk file backup).
  String exportJson() => const JsonEncoder.withIndent('  ').convert(data.toJson());

  /// Tulis file backup ke folder sementara; path dipakai untuk share sheet.
  Future<String> exportToTempFile() => Storage.writeExport(exportJson());

  /// Impor data dari teks JSON. Melempar Exception bila format tidak dikenali.
  Future<void> importJson(String raw) async {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('File backup tidak dikenali (bukan objek JSON).');
    }
    if (!decoded.containsKey('reviews') && !decoded.containsKey('version')) {
      throw Exception('File ini bukan backup MesinMind.');
    }
    data = AppData.fromJson(decoded);
    _rebuildIndex();
    await _persist();
  }

  // -------------------------------------------------------------- statistik
  /// Jumlah kartu yang sudah dikuasai (interval >= 21 hari).
  int masteredCount(String subjectId) => cardsOf(subjectId)
      .where((c) => reviewOf(c.id).mastered)
      .toList()
      .length;

  int masteredCountAll() =>
      allCards.where((c) => reviewOf(c.id).mastered).length;

  /// Kartu yang sudah pernah diulang minimal satu kali.
  int startedCount() =>
      data.reviews.values.where((r) => r.reps > 0 || r.lapses > 0).length;

  /// Streak yang masih relevan (0 bila terakhir belajar bukan hari ini/kemarin).
  int get currentStreak {
    final last = data.streak.lastDay;
    if (last.isEmpty) return 0;
    final d = DateTime.tryParse(last);
    if (d == null) return 0;
    final diff = daysBetween(d, today());
    return diff <= 1 ? data.streak.count : 0;
  }

  /// Deret jumlah aktivitas [days] hari terakhir (indeks 0 = paling lama).
  List<int> activitySeries(int days) => [
        for (var i = days - 1; i >= 0; i--)
          data.streak.activity[
                  dayKey(today().subtract(Duration(days: i)))] ??
              0
      ];

  /// Mata kuliah terlemah berdasarkan akurasi kuis (yang sudah punya data).
  List<Subject> weakestSubjects({int limit = 3}) {
    final withData =
        subjects.where((s) => resultsOf(s.id).isNotEmpty).toList()
          ..sort((a, b) => accuracyOf(a.id).compareTo(accuracyOf(b.id)));
    return withData.take(limit).toList();
  }

  /// Bab/topik terlemah: diambil dari mata kuliah dengan akurasi kuis terendah.
  List<String> weakestChapters({int limit = 3}) {
    final res = <String>[];
    for (final s in weakestSubjects(limit: limit)) {
      for (final ch in quizzesOf(s.id).map((q) => q.chapter).toSet()) {
        res.add('${s.name} — $ch');
      }
    }
    return res.take(limit).toList();
  }

  // ---------------------------------------------------------- pencarian global
  /// Cari kartu, rumus, soal, dan catatan sekaligus.
  List<SearchHit> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.length < 2) return const [];
    final hits = <SearchHit>[];
    for (final c in allCards) {
      if (c.front.toLowerCase().contains(q) || c.back.toLowerCase().contains(q)) {
        hits.add(SearchHit(
          kind: 'Kartu',
          title: c.front,
          subtitle: subjectName(c.subjectId),
          subjectId: c.subjectId,
          cardId: c.id,
        ));
      }
    }
    for (final f in allFormulas) {
      if (f.name.toLowerCase().contains(q) ||
          f.description.toLowerCase().contains(q)) {
        hits.add(SearchHit(
          kind: 'Rumus',
          title: f.name,
          subtitle: subjectName(f.subjectId),
          subjectId: f.subjectId,
          formulaId: f.id,
        ));
      }
    }
    for (final qz in allQuizzes) {
      if (qz.question.toLowerCase().contains(q)) {
        hits.add(SearchHit(
          kind: 'Soal',
          title: qz.question,
          subtitle: subjectName(qz.subjectId),
          subjectId: qz.subjectId,
          quizId: qz.id,
        ));
      }
    }
    for (final n in data.notes) {
      if (n.text.toLowerCase().contains(q) || n.topic.toLowerCase().contains(q)) {
        hits.add(SearchHit(
          kind: 'Catatan',
          title: n.topic,
          subtitle: subjectName(n.subjectId),
          subjectId: n.subjectId,
        ));
      }
    }
    return hits.take(60).toList();
  }
}

/// Satu hasil pencarian global.
class SearchHit {
  final String kind; // Kartu / Rumus / Soal / Catatan
  final String title;
  final String subtitle;
  final String subjectId;
  final String? cardId;
  final String? formulaId;
  final String? quizId;

  const SearchHit({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.subjectId,
    this.cardId,
    this.formulaId,
    this.quizId,
  });
}
