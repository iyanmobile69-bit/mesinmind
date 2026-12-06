// Pusat kuis: pilih mata kuliah, acak semua, atau mode ujian dengan timer.
import 'package:flutter/material.dart';

import '../app.dart';
import '../theme.dart';
import '../widgets/stat_tile.dart';
import 'quiz_play_screen.dart';

class QuizHubScreen extends StatelessWidget {
  const QuizHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final all = state.allQuizzes;

    return Scaffold(
      appBar: AppBar(title: const Text('Kuis')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SectionCard(
            title: 'LATIH CAMPURAN',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Soal dari semua mata kuliah, urutan acak. Cocok untuk '
                  'pemanasan 5-10 menit.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.shuffle),
                    label: const Text('Mulai kuis campuran (15 soal)'),
                    onPressed: all.isEmpty
                        ? null
                        : () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => QuizPlayScreen(
                                quizzes:
                                    ([...all]..shuffle()).take(15).toList(),
                                subjectId: '',
                                mode: 'campuran',
                                title: 'Kuis campuran',
                              ),
                            )),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.timer_outlined),
                    label: const Text('Ujian campuran (20 soal, 20 menit)'),
                    onPressed: all.isEmpty
                        ? null
                        : () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => QuizPlayScreen(
                                quizzes:
                                    ([...all]..shuffle()).take(20).toList(),
                                subjectId: '',
                                mode: 'ujian',
                                title: 'Ujian campuran',
                                timerMinutes: 20,
                              ),
                            )),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Per mata kuliah', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          for (final s in state.subjects)
            if (state.quizzesOf(s.id).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _SubjectQuizTile(subjectId: s.id),
              ),
        ],
      ),
    );
  }
}

class _SubjectQuizTile extends StatelessWidget {
  const _SubjectQuizTile({required this.subjectId});

  final String subjectId;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final quizzes = state.quizzesOf(subjectId);
    final acc = state.accuracyOf(subjectId);
    final attempts = state.resultsOf(subjectId).length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.45),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  state.subjectName(subjectId),
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              InfoChip(
                text: attempts == 0
                    ? '${quizzes.length} soal'
                    : '${quizzes.length} soal | ${(acc * 100).round()}%',
                color: attempts == 0 ? Colors.blueGrey : Colors.teal,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => QuizPlayScreen(
                        quizzes: ([...quizzes]..shuffle()),
                        subjectId: subjectId,
                        mode: 'campuran',
                        title: state.subjectName(subjectId),
                      ),
                    ),
                  ),
                  child: const Text('Acak semua'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => QuizPlayScreen(
                        quizzes: ([...quizzes]..shuffle()).take(10).toList(),
                        subjectId: subjectId,
                        mode: 'ujian',
                        title: 'Ujian',
                        timerMinutes: 10,
                      ),
                    ),
                  ),
                  child: const Text('Ujian 10 menit'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
