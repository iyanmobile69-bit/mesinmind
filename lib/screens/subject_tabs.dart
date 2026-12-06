// Isi tab pada layar mata kuliah: Kuis, Hitungan, Feynman, Catatan.
import 'package:flutter/material.dart';

import '../app.dart';
import '../models/content_models.dart';
import '../theme.dart';
import '../widgets/stat_tile.dart';
import 'feynman_screen.dart';
import 'quiz_play_screen.dart';
import 'worked_screen.dart';

/// Tab Kuis: per bab, acak campuran, atau mode ujian dengan timer.
class QuizTab extends StatelessWidget {
  const QuizTab({super.key, required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final quizzes = state.quizzesOf(subject.id);
    final chapters = <String, List<Quiz>>{};
    for (final q in quizzes) {
      chapters.putIfAbsent(q.chapter, () => []).add(q);
    }
    final acc = state.accuracyOf(subject.id);
    final attempts = state.resultsOf(subject.id).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: StatTile(
                value: '${quizzes.length}',
                label: 'Total soal',
                icon: Icons.quiz_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile(
                value: attempts == 0 ? '—' : '${(acc * 100).round()}%',
                label: 'Akurasi',
                icon: Icons.track_changes,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile(
                value: '$attempts',
                label: 'Sesi selesai',
                icon: Icons.history,
                color: Colors.teal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.shuffle),
            label: Text('Acak semua soal (${quizzes.length})'),
            onPressed: quizzes.isEmpty
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => QuizPlayScreen(
                        quizzes: ([...quizzes]..shuffle()),
                        subjectId: subject.id,
                        mode: 'campuran',
                        title: 'Acak ${subject.name}',
                      ),
                    )),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.timer_outlined),
            label: const Text('Mode ujian (10 soal, 10 menit)'),
            onPressed: quizzes.isEmpty
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => QuizPlayScreen(
                        quizzes: ([...quizzes]..shuffle()).take(10).toList(),
                        subjectId: subject.id,
                        mode: 'ujian',
                        title: 'Ujian ${subject.name}',
                        timerMinutes: 10,
                      ),
                    )),
          ),
        ),
        const SizedBox(height: 20),
        Text('Per bab', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        for (final entry in chapters.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: BigActionButton(
              icon: Icons.topic_outlined,
              label: entry.key,
              subtitle: '${entry.value.length} soal',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => QuizPlayScreen(
                  quizzes: ([...entry.value]..shuffle()),
                  subjectId: subject.id,
                  mode: 'bab',
                  title: entry.key,
                ),
              )),
            ),
          ),
      ],
    );
  }
}

/// Tab Hitungan: daftar soal latihan bertahap.
class WorkedTab extends StatelessWidget {
  const WorkedTab({super.key, required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    if (subject.worked.isEmpty) {
      return const EmptyState(
        icon: Icons.calculate_outlined,
        text: 'Belum ada soal hitungan untuk mata kuliah ini.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: subject.worked.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final w = subject.worked[i];
        return BigActionButton(
          icon: Icons.functions,
          label: w.title,
          subtitle: '${w.steps.length} langkah penyelesaian',
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => WorkedDetailScreen(problem: w),
          )),
        );
      },
    );
  }
}

/// Tab Feynman: daftar konsep untuk dijelaskan dengan kata sendiri.
class FeynmanTab extends StatelessWidget {
  const FeynmanTab({super.key, required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (subject.feynman.isEmpty) {
      return const EmptyState(
        icon: Icons.record_voice_over_outlined,
        text: 'Belum ada konsep Feynman untuk mata kuliah ini.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: subject.feynman.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final p = subject.feynman[i];
        final saved = state.feynmanEntry(p.id);
        return BigActionButton(
          icon: saved == null ? Icons.edit_outlined : Icons.check_circle_outline,
          label: p.concept,
          subtitle: saved == null
              ? 'Belum pernah kamu jelaskan'
              : 'Sudah dijelaskan — ketuk untuk membandingkan',
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => FeynmanDetailScreen(prompt: p),
          )),
        );
      },
    );
  }
}

/// Tab Catatan: catatan pribadi per topik.
class NotesTab extends StatelessWidget {
  const NotesTab({super.key, required this.subject});

  final Subject subject;

  Future<void> _addOrEdit(BuildContext context, {String? topicInit, String? textInit}) async {
    final state = AppScope.of(context);
    final topicCtrl = TextEditingController(text: topicInit ?? '');
    final textCtrl = TextEditingController(text: textInit ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(topicInit == null ? 'Catatan baru' : 'Ubah catatan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: topicCtrl,
                decoration: const InputDecoration(
                  labelText: 'Topik',
                  hintText: 'contoh: Tegangan lentur',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textCtrl,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Isi catatan',
                  hintText: 'Tulis pemahamanmu dengan kata sendiri...',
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
    if (ok == true && topicCtrl.text.trim().isNotEmpty) {
      await state.saveNote(
        subjectId: subject.id,
        topic: topicCtrl.text.trim(),
        text: textCtrl.text,
      );
    }
    topicCtrl.dispose();
    textCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final notes = state.notesOf(subject.id);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Tambah catatan'),
            onPressed: () => _addOrEdit(context),
          ),
        ),
        const SizedBox(height: 16),
        if (notes.isEmpty)
          Text(
            'Belum ada catatan. Tulis rangkuman singkat tiap topik di sini.',
            style: theme.textTheme.bodySmall,
          ),
        for (final n in notes)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SectionCard(
              title: n.topic.toUpperCase(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(n.text, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.edit, size: 16),
                        label: const Text('Ubah'),
                        onPressed: () => _addOrEdit(
                          context,
                          topicInit: n.topic,
                          textInit: n.text,
                        ),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('Hapus'),
                        onPressed: () => state.saveNote(
                          subjectId: subject.id,
                          topic: n.topic,
                          text: '',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
