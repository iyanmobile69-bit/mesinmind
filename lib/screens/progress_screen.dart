// Dashboard progres: streak, grafik aktivitas, akurasi, topik terlemah.
import 'package:flutter/material.dart';

import '../app.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/activity_chart.dart';
import '../widgets/stat_tile.dart';
import 'settings_screen.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final series = state.activitySeries(_days);
    final labels = _days == 7
        ? [
            for (var i = 6; i >= 0; i--)
              kDayShort[today().subtract(Duration(days: i)).weekday - 1]
          ]
        : null;
    final totalActivity = series.fold<int>(0, (a, b) => a + b);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progres'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  value: '${state.currentStreak}',
                  label: 'Streak (hari)',
                  icon: Icons.local_fire_department,
                  color: Colors.deepOrange,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  value: '${state.masteredCountAll()}',
                  label: 'Kartu dikuasai',
                  icon: Icons.verified_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  value: '${state.startedCount()}',
                  label: 'Kartu dilatih',
                  icon: Icons.repeat,
                  color: Colors.indigo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'AKTIVITAS BELAJAR',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$totalActivity aktivitas dalam $_days hari',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    SegmentedButton<int>(
                      showSelectedIcon: false,
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                      ),
                      segments: const [
                        ButtonSegment(value: 7, label: Text('7')),
                        ButtonSegment(value: 30, label: Text('30')),
                      ],
                      selected: {_days},
                      onSelectionChanged: (v) =>
                          setState(() => _days = v.first),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ActivityChart(values: series, labels: labels),
                const SizedBox(height: 8),
                Text(
                  'Satu batang = satu hari. Aktivitas dihitung dari kartu yang '
                  'dinilai, kuis yang dikerjakan, dan penjelasan Feynman.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'AKURASI KUIS PER MATA KULIAH',
            child: _AccuracyList(),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'TOPIK TERLEMAH',
            child: _WeakTopics(),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'RINGKASAN',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total kartu: ${state.allCards.length} · '
                  'jatuh tempo hari ini: ${state.dueCount()}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Sesi kuis: ${state.data.results.length} · '
                  'Feynman: ${state.data.feynmanEntries.length} · '
                  'catatan: ${state.data.notes.length}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Daftar akurasi kuis per mata kuliah (diurutkan dari terendah).
class _AccuracyList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final withData = state.subjects
        .where((s) => state.resultsOf(s.id).isNotEmpty)
        .toList();
    if (withData.isEmpty) {
      return Text(
        'Belum ada data. Kerjakan kuis untuk mengisi bagian ini.',
        style: theme.textTheme.bodySmall,
      );
    }
    withData.sort(
        (a, b) => state.accuracyOf(a.id).compareTo(state.accuracyOf(b.id)));
    return Column(
      children: [
        for (final s in withData)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(s.name, style: theme.textTheme.bodyMedium),
                    ),
                    Text(
                      '${(state.accuracyOf(s.id) * 100).round()}%',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: state.accuracyOf(s.id) < 0.7
                            ? Colors.redAccent
                            : Colors.teal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: state.accuracyOf(s.id),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Daftar topik terlemah berdasarkan akurasi kuis terendah.
class _WeakTopics extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final weak = state.weakestChapters();
    if (weak.isEmpty) {
      return Text(
        'Belum ada topik lemah yang terdeteksi.',
        style: theme.textTheme.bodySmall,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final w in weak)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const Icon(Icons.arrow_right, size: 18),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(w, style: theme.textTheme.bodyMedium),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
