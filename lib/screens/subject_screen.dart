// Detail mata kuliah: flashcard, kuis per bab, hitungan, Feynman, catatan.
import 'package:flutter/material.dart' hide Card;

import '../app.dart';
import '../models/content_models.dart';
import '../theme.dart';
import '../widgets/stat_tile.dart';
import 'feynman_screen.dart';
import 'quiz_play_screen.dart';
import 'review_screen.dart';
import 'subject_tabs.dart';
import 'worked_screen.dart';

class SubjectScreen extends StatelessWidget {
  const SubjectScreen({super.key, required this.subjectId});

  final String subjectId;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final subject = state.subject(subjectId);
    if (subject == null) {
      return Scaffold(appBar: AppBar(), body: const Text('Mata kuliah tidak ada'));
    }
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(subject.name, style: const TextStyle(fontSize: 18)),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Flashcard'),
              Tab(text: 'Kuis'),
              Tab(text: 'Hitungan'),
              Tab(text: 'Feynman'),
              Tab(text: 'Catatan'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _FlashcardTab(subject: subject),
            QuizTab(subject: subject),
            WorkedTab(subject: subject),
            FeynmanTab(subject: subject),
            NotesTab(subject: subject),
          ],
        ),
      ),
    );
  }
}

class _FlashcardTab extends StatelessWidget {
  const _FlashcardTab({required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final total = state.cardsOf(subject.id).length;
    final due = state.dueCount(subjectId: subject.id);
    final mastered = state.masteredCount(subject.id);
    final started = state
        .cardsOf(subject.id)
        .where((c) => state.reviewOf(c.id).reps > 0)
        .length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: StatTile(
                value: '$due',
                label: 'Jatuh tempo',
                icon: Icons.schedule,
                color: Colors.deepOrange,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile(
                value: '$started/$total',
                label: 'Sudah diulang',
                icon: Icons.repeat,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile(
                value: '$mastered',
                label: 'Dikuasai',
                icon: Icons.verified_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.play_arrow),
            label: Text(due == 0 ? 'Latih 20 kartu acak' : 'Review $due kartu'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ReviewScreen(
                  subjectId: subject.id,
                  subjectName: subject.name,
                  dueOnly: due > 0,
                  limit: due > 0 ? null : 20,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Daftar kartu (${subject.cards.length})',
            style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        for (final c in state.cardsOf(subject.id))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _CardRow(card: c),
          ),
      ],
    );
  }
}

class _CardRow extends StatelessWidget {
  const _CardRow({required this.card});

  final Card card;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final rs = state.reviewOf(card.id);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(card.front,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Row(
            children: [
              InfoChip(
                text: rs.intervalDays == 0
                    ? 'baru'
                    : 'ulang ${rs.intervalDays} hari',
                color: rs.mastered ? Colors.teal : Colors.blueGrey,
              ),
              const SizedBox(width: 6),
              if (card.needsVerify)
                const InfoChip(
                  text: 'perlu verifikasi',
                  color: Colors.orange,
                  icon: Icons.help_outline,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
