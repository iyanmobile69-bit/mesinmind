// Layar "Belajar": daftar mata kuliah + pintu masuk ke semua mode belajar.
import 'package:flutter/material.dart';

import '../app.dart';
import '../theme.dart';
import '../widgets/stat_tile.dart';
import 'review_screen.dart';
import 'subject_screen.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final due = state.dueCount();

    return Scaffold(
      appBar: AppBar(title: const Text('Belajar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SectionCard(
            title: 'REVIEW HARI INI',
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    due == 0
                        ? 'Semua kartu sudah diulang hari ini.'
                        : '$due kartu jatuh tempo',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ReviewScreen(
                        dueOnly: due > 0,
                        limit: 20,
                      ),
                    ),
                  ),
                  child: Text(due == 0 ? 'Latih acak' : 'Mulai'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Mata kuliah', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          for (final s in state.subjects) ...[
            _SubjectTile(subjectId: s.id),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _SubjectTile extends StatelessWidget {
  const _SubjectTile({required this.subjectId});

  final String subjectId;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final subject = state.subject(subjectId);
    if (subject == null) return const SizedBox.shrink();
    final total = state.cardsOf(subjectId).length;
    final due = state.dueCount(subjectId: subjectId);
    final mastered = state.masteredCount(subjectId);
    final progress = total == 0 ? 0.0 : mastered / total;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => SubjectScreen(subjectId: subjectId)),
      ),
      child: Container(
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
                    subject.name,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                if (due > 0)
                  InfoChip(
                    text: '$due jatuh tempo',
                    color: Colors.deepOrange,
                    icon: Icons.schedule,
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              subject.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: progress, minHeight: 6),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text('$mastered/$total dikuasai',
                    style: theme.textTheme.labelSmall),
                const Spacer(),
                Text('${subject.quizzes.length} soal',
                    style: theme.textTheme.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
