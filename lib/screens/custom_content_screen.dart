// Kartu & soal buatan pengguna: tambah dan hapus materi sendiri.
import 'package:flutter/material.dart';

import '../app.dart';
import '../theme.dart';
import '../widgets/math_text.dart';
import '../widgets/stat_tile.dart';

class MyContentScreen extends StatelessWidget {
  const MyContentScreen({super.key});

  Future<void> _addCard(BuildContext context) async {
    final state = AppScope.of(context);
    if (state.subjects.isEmpty) return;
    String subjectId = state.subjects.first.id;
    final front = TextEditingController();
    final back = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kartu baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: subjectId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Mata kuliah'),
                items: [
                  for (final s in state.subjects)
                    DropdownMenuItem(value: s.id, child: Text(s.name)),
                ],
                onChanged: (v) => subjectId = v ?? subjectId,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: front,
                decoration: const InputDecoration(
                  labelText: 'Sisi depan (pertanyaan)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: back,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Sisi belakang (jawaban)',
                  helperText: 'Rumus di antara tanda dollar, contoh: F = m a',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (ok == true &&
        front.text.trim().isNotEmpty &&
        back.text.trim().isNotEmpty) {
      await state.addCustomCard(
        subjectId: subjectId,
        front: front.text.trim(),
        back: back.text.trim(),
      );
    }
    front.dispose();
    back.dispose();
  }

  Future<void> _addQuiz(BuildContext context) async {
    final state = AppScope.of(context);
    if (state.subjects.isEmpty) return;
    String subjectId = state.subjects.first.id;
    final question = TextEditingController();
    final opts = [
      TextEditingController(),
      TextEditingController(),
      TextEditingController(),
      TextEditingController(),
    ];
    final explanation = TextEditingController();
    int answerIndex = 0;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Soal pilihan ganda baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: subjectId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Mata kuliah'),
                  items: [
                    for (final s in state.subjects)
                      DropdownMenuItem(value: s.id, child: Text(s.name)),
                  ],
                  onChanged: (v) => subjectId = v ?? subjectId,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: question,
                  decoration: const InputDecoration(
                    labelText: 'Pertanyaan',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: answerIndex,
                  decoration:
                      const InputDecoration(labelText: 'Jawaban benar'),
                  items: [
                    for (var i = 0; i < 4; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text('Pilihan ${String.fromCharCode(65 + i)}'),
                      ),
                  ],
                  onChanged: (v) => setLocal(() => answerIndex = v ?? 0),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextField(
                      controller: opts[i],
                      decoration: InputDecoration(
                        labelText: 'Pilihan ${String.fromCharCode(65 + i)}',
                        isDense: true,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                TextField(
                  controller: explanation,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Pembahasan',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    final options = opts.map((c) => c.text.trim()).toList();
    if (ok == true &&
        question.text.trim().isNotEmpty &&
        options.every((o) => o.isNotEmpty)) {
      await state.addCustomQuiz(
        subjectId: subjectId,
        question: question.text.trim(),
        options: options,
        answerIndex: answerIndex,
        explanation: explanation.text.trim(),
      );
    }
    question.dispose();
    for (final c in opts) {
      c.dispose();
    }
    explanation.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final cards = state.customCards;
    final quizzes = state.customQuizzes;

    return Scaffold(
      appBar: AppBar(title: const Text('Kartu & soal saya')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Materi yang kamu tambahkan ikut masuk ke review harian dan kuis '
            'campuran. Rumus bisa ditulis di antara tanda dollar, contoh: '
            'F = m a (tulis sebagai \$F = m a\$).',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.add_card),
                  label: const Text('Kartu'),
                  onPressed: () => _addCard(context),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.quiz_outlined),
                  label: const Text('Soal PG'),
                  onPressed: () => _addQuiz(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Kartu saya (${cards.length})',
              style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          if (cards.isEmpty)
            Text('Belum ada kartu buatan sendiri.',
                style: theme.textTheme.bodySmall),
          for (var i = 0; i < cards.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MathText(
                      cards[i].front,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    MathText(cards[i].back, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        InfoChip(text: state.subjectName(cards[i].subjectId)),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Hapus kartu',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => state.deleteCustomCard(i),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text('Soal saya (${quizzes.length})',
              style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          if (quizzes.isEmpty)
            Text('Belum ada soal buatan sendiri.',
                style: theme.textTheme.bodySmall),
          for (var i = 0; i < quizzes.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MathText(
                      quizzes[i].question,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    for (var j = 0; j < quizzes[i].options.length; j++)
                      MathText(
                        '${String.fromCharCode(65 + j)}. '
                        '${quizzes[i].options[j]}'
                        '${j == quizzes[i].answerIndex ? '  (benar)' : ''}',
                        style: theme.textTheme.bodySmall,
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        InfoChip(text: state.subjectName(quizzes[i].subjectId)),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Hapus soal',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => state.deleteCustomQuiz(i),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
