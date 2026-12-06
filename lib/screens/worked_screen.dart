// Latihan soal hitungan bertahap: coba dulu, lalu buka langkah satu per satu.
import 'package:flutter/material.dart';

import '../app.dart';
import '../models/content_models.dart';
import '../theme.dart';
import '../widgets/math_text.dart';
import '../widgets/stat_tile.dart';

/// Daftar semua soal hitungan (bisa difilter per mata kuliah).
class WorkedListScreen extends StatelessWidget {
  const WorkedListScreen({super.key, this.subjectId});

  final String? subjectId;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final subjects = state.subjects
        .where((s) => s.worked.isNotEmpty)
        .where((s) => subjectId == null || s.id == subjectId)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Latihan hitungan')),
      body: subjects.isEmpty
          ? const EmptyState(
              icon: Icons.calculate_outlined,
              text: 'Belum ada soal hitungan.',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Coba selesaikan dulu di kertas, lalu buka langkah '
                  'penyelesaian satu per satu untuk membandingkan caramu.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                for (final s in subjects) ...[
                  Text(s.name, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  for (final w in s.worked)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: BigActionButton(
                        icon: Icons.functions,
                        label: w.title,
                        subtitle: '${w.steps.length} langkah',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => WorkedDetailScreen(problem: w),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }
}

/// Detail satu soal hitungan dengan langkah yang dibuka bertahap.
class WorkedDetailScreen extends StatefulWidget {
  const WorkedDetailScreen({super.key, required this.problem});

  final WorkedProblem problem;

  @override
  State<WorkedDetailScreen> createState() => _WorkedDetailScreenState();
}

class _WorkedDetailScreenState extends State<WorkedDetailScreen> {
  int _visible = 0;
  final TextEditingController _attempt = TextEditingController();

  @override
  void dispose() {
    _attempt.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final p = widget.problem;
    final allOpen = _visible >= p.steps.length;

    return Scaffold(
      appBar:
          AppBar(title: Text(p.title, style: const TextStyle(fontSize: 16))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'SOAL',
            child: MathText(
              p.problem,
              style: t.textTheme.bodyLarge?.copyWith(height: 1.5),
              mathScale: 1.15,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _attempt,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Coba dulu di sini (tidak dinilai)',
              hintText: 'Tulis besaran yang diketahui, rumus, dan hasilmu...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.unfold_more),
                  onPressed: allOpen
                      ? null
                      : () => setState(() => _visible = _visible + 1),
                  label: Text(allOpen
                      ? 'Semua langkah terbuka'
                      : 'Buka langkah ${_visible + 1}'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Buka semua langkah',
                onPressed: allOpen
                    ? null
                    : () => setState(() => _visible = p.steps.length),
                icon: const Icon(Icons.done_all),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < p.steps.length; i++)
            if (i < _visible)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _StepCard(step: p.steps[i], index: i + 1),
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: t.dividerColor),
                  ),
                  child: Text(
                    'Langkah ${i + 1}: ${p.steps[i].label} - belum dibuka',
                    style: t.textTheme.bodySmall,
                  ),
                ),
              ),
          if (allOpen && p.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            SectionCard(
              title: 'CATATAN',
              child: MathText(p.note, style: t.textTheme.bodySmall),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.step, required this.index});

  final WorkedStep step;
  final int index;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SectionCard(
      title: 'LANGKAH $index - ${step.label.toUpperCase()}',
      child: MathText(
        step.text,
        style: t.textTheme.bodyMedium?.copyWith(height: 1.5),
        mathScale: 1.15,
      ),
    );
  }
}
