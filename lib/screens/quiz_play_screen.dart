// Sesi kuis: pilihan ganda & isian singkat, selalu ada pembahasan.
// Mode "ujian" menambahkan timer.
import 'dart:async';

import 'package:flutter/material.dart';

import '../app.dart';
import '../models/content_models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/math_text.dart';
import '../widgets/stat_tile.dart';

class QuizPlayScreen extends StatefulWidget {
  const QuizPlayScreen({
    super.key,
    required this.quizzes,
    required this.subjectId,
    required this.mode,
    required this.title,
    this.timerMinutes,
  });

  final List<Quiz> quizzes;
  final String subjectId;
  final String mode; // 'bab' | 'campuran' | 'ujian'
  final String title;
  final int? timerMinutes;

  @override
  State<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends State<QuizPlayScreen> {
  int _idx = 0;
  bool _answered = false;
  int? _selected;
  final TextEditingController _input = TextEditingController();
  final Map<int, bool> _answerLog = {};
  int _correct = 0;
  bool _finished = false;
  Timer? _timer;
  int _secondsLeft = 0;

  bool get _isExam => widget.timerMinutes != null;

  @override
  void initState() {
    super.initState();
    if (widget.timerMinutes != null) {
      _secondsLeft = widget.timerMinutes! * 60;
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        setState(() => _secondsLeft--);
        if (_secondsLeft <= 0) {
          t.cancel();
          _finish();
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _input.dispose();
    super.dispose();
  }

  Quiz get _q => widget.quizzes[_idx];

  void _check() {
    final q = _q;
    final isCorrect = q.type == QuizType.multipleChoice
        ? _selected == q.answerIndex
        : q.checkShortAnswer(_input.text);
    setState(() {
      _answered = true;
      _answerLog[_idx] = isCorrect;
      if (isCorrect) _correct++;
    });
  }

  void _next() {
    if (_idx + 1 >= widget.quizzes.length) {
      _finish();
      return;
    }
    setState(() {
      _idx++;
      _answered = false;
      _selected = null;
      _input.clear();
    });
  }

  Future<void> _finish() async {
    if (_finished) return;
    _timer?.cancel();
    setState(() => _finished = true);
    await _saveResults(AppScope.of(context));
  }

  /// Simpan hasil; untuk kuis campuran hasil dipisah per mata kuliah.
  Future<void> _saveResults(AppState state) async {
    if (widget.subjectId.isNotEmpty || widget.quizzes.isEmpty) {
      await state.addQuizResult(
        subjectId: widget.subjectId,
        mode: widget.mode,
        correct: _correct,
        total: widget.quizzes.length,
      );
      return;
    }
    final perSubject = <String, List<int>>{};
    for (final e in _answerLog.entries) {
      final q = widget.quizzes[e.key];
      perSubject.putIfAbsent(q.subjectId, () => [0, 0]);
      perSubject[q.subjectId]![1] += 1;
      if (e.value) perSubject[q.subjectId]![0] += 1;
    }
    for (final e in perSubject.entries) {
      await state.addQuizResult(
        subjectId: e.key,
        mode: widget.mode,
        correct: e.value[0],
        total: e.value[1],
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    if (_finished) return _resultView(context);
    final theme = Theme.of(context);
    final q = _q;
    final canCheck = q.type == QuizType.multipleChoice
        ? _selected != null
        : _input.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontSize: 16)),
        actions: [
          if (_isExam)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: InfoChip(
                  icon: Icons.timer_outlined,
                  text: '${(_secondsLeft ~/ 60).toString().padLeft(2, '0')}:'
                      '${(_secondsLeft % 60).toString().padLeft(2, '0')}',
                  color: _secondsLeft < 60 ? Colors.redAccent : null,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(value: (_idx + 1) / widget.quizzes.length),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      InfoChip(text: 'Soal ${_idx + 1}/${widget.quizzes.length}'),
                      InfoChip(
                        text: q.type == QuizType.multipleChoice
                            ? 'Pilihan ganda'
                            : 'Isian singkat',
                        color: Colors.indigo,
                      ),
                      if (q.chapter.isNotEmpty)
                        InfoChip(text: q.chapter, color: Colors.blueGrey),
                      if (q.needsVerify)
                        const InfoChip(
                          text: 'perlu verifikasi',
                          color: Colors.orange,
                          icon: Icons.help_outline,
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  MathText(
                    q.question,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                    mathScale: 1.1,
                  ),
                  const SizedBox(height: 16),
                  if (q.type == QuizType.multipleChoice)
                    ..._options(q, theme)
                  else
                    _shortAnswerField(theme),
                  const SizedBox(height: 16),
                  if (!_answered)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: canCheck ? _check : null,
                        child: const Text('Periksa jawaban'),
                      ),
                    ),
                  if (_answered) ..._explanation(q, theme),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Tombol pilihan ganda berukuran besar (mudah ditekan satu tangan).
  List<Widget> _options(Quiz q, ThemeData theme) {
    return [
      for (var i = 0; i < q.options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Builder(builder: (context) {
            final isCorrect = i == q.answerIndex;
            final isChosen = i == _selected;
            Color? bg;
            Color? border;
            if (_answered && isCorrect) {
              bg = Colors.teal.withOpacity(0.14);
              border = Colors.teal;
            } else if (_answered && isChosen && !isCorrect) {
              bg = Colors.redAccent.withOpacity(0.12);
              border = Colors.redAccent;
            } else if (isChosen) {
              bg = theme.colorScheme.primary.withOpacity(0.12);
              border = theme.colorScheme.primary;
            }
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _answered ? null : () => setState(() => _selected = i),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: border ?? theme.dividerColor.withOpacity(0.5),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${String.fromCharCode(65 + i)}. ',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Expanded(child: MathText(q.options[i])),
                    if (_answered && isCorrect)
                      const Icon(Icons.check_circle,
                          color: Colors.teal, size: 18),
                    if (_answered && isChosen && !isCorrect)
                      const Icon(Icons.cancel,
                          color: Colors.redAccent, size: 18),
                  ],
                ),
              ),
            );
          }),
        ),
    ];
  }

  Widget _shortAnswerField(ThemeData theme) {
    return TextField(
      controller: _input,
      enabled: !_answered,
      decoration: InputDecoration(
        labelText: 'Jawaban singkat',
        hintText: 'contoh: 12.5 atau Newton',
        helperText: 'Boleh pakai koma atau titik desimal',
        helperStyle: theme.textTheme.bodySmall,
        border: const OutlineInputBorder(),
      ),
      onChanged: (_) => setState(() {}),
      onSubmitted: (_) {
        if (!_answered && _input.text.trim().isNotEmpty) _check();
      },
    );
  }

  /// Pembahasan jawaban + tombol lanjut.
  List<Widget> _explanation(Quiz q, ThemeData theme) {
    final isCorrect = _answerLog[_idx] ?? false;
    final correctText = q.type == QuizType.multipleChoice
        ? (q.answerIndex >= 0 && q.answerIndex < q.options.length
            ? q.options[q.answerIndex]
            : '-')
        : q.answerText;
    return [
      Row(
        children: [
          Icon(
            isCorrect ? Icons.check_circle : Icons.cancel,
            color: isCorrect ? Colors.teal : Colors.redAccent,
          ),
          const SizedBox(width: 8),
          Text(
            isCorrect ? 'Benar!' : 'Belum tepat',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: isCorrect ? Colors.teal : Colors.redAccent,
            ),
          ),
        ],
      ),
      if (!isCorrect) ...[
        const SizedBox(height: 6),
        MathText(
          'Jawaban benar: $correctText',
          style: theme.textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
      const SizedBox(height: 12),
      SectionCard(
        title: 'PEMBAHASAN',
        child: MathText(
          q.explanation.isEmpty ? 'Belum ada pembahasan.' : q.explanation,
          style: theme.textTheme.bodyMedium,
        ),
      ),
      const SizedBox(height: 16),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: _next,
          child: Text(
            _idx + 1 >= widget.quizzes.length
                ? 'Lihat hasil'
                : 'Soal berikutnya',
          ),
        ),
      ),
    ];
  }

  Widget _resultView(BuildContext context) {
    final theme = Theme.of(context);
    final total = widget.quizzes.length;
    final score = total == 0 ? 0 : (_correct / total * 100).round();
    final wrong = widget.quizzes.asMap().entries
        .where((e) => _answerLog[e.key] == false)
        .map((e) => e.value)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil kuis')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            child: Column(
              children: [
                Text(
                  '$score%',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: score >= 70 ? Colors.teal : Colors.orange,
                  ),
                ),
                Text('$_correct benar dari $total soal',
                    style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text('Mode: ${widget.mode}', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (wrong.isEmpty)
            const EmptyState(
              icon: Icons.emoji_events_outlined,
              text: 'Semua jawaban benar. Luar biasa!',
            ),
          if (wrong.isNotEmpty) ...[
            Text('Soal yang perlu diulang', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            for (final q in wrong)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MathText(
                        q.question,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      MathText(
                        'Jawaban benar: ${_correctAnswerText(q)}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      MathText(q.explanation,
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  String _correctAnswerText(Quiz q) {
    if (q.type == QuizType.multipleChoice) {
      if (q.answerIndex >= 0 && q.answerIndex < q.options.length) {
        return q.options[q.answerIndex];
      }
      return '-';
    }
    return q.answerText;
  }
}
