// Beranda: ringkasan hari ini, aksi cepat, dan topik terlemah.
import 'package:flutter/material.dart';

import '../app.dart';
import '../theme.dart';
import '../widgets/stat_tile.dart';
import 'custom_content_screen.dart';
import 'feynman_screen.dart';
import 'quiz_play_screen.dart';
import 'review_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'worked_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 19) return 'Selamat sore';
    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final due = state.dueCount();
    final total = state.allCards.length;
    final mastered = state.masteredCountAll();
    final streak = state.currentStreak;

    // Akurasi rata-rata dari mata kuliah yang sudah pernah dikerjakan.
    final withData =
        state.subjects.where((s) => state.resultsOf(s.id).isNotEmpty).toList();
    final accuracy = withData.isEmpty
        ? 0.0
        : withData
                .map((s) => state.accuracyOf(s.id))
                .reduce((a, b) => a + b) /
            withData.length;

    final weak = state.weakestSubjects();
    final tip = kTips[DateTime.now().day % kTips.length];

    return Scaffold(
      appBar: AppBar(
        title: const Text('MesinMind'),
        actions: [
          IconButton(
            tooltip: 'Cari materi',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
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
          Text(
            '${_greeting()}!',
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Belajar sedikit tiap hari lebih kuat daripada SKS semalam.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'FOKUS HARI INI',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  due == 0
                      ? 'Tidak ada kartu jatuh tempo. Mantap!'
                      : '$due kartu menunggu diulang',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kartu diulang tepat sebelum kamu lupa (algoritma SM-2).',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.play_arrow),
                    label:
                        Text(due == 0 ? 'Latih kartu acak' : 'Review hari ini'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ReviewScreen(
                          dueOnly: due > 0,
                          limit: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  value: '$streak hari',
                  label: 'Streak belajar',
                  icon: Icons.local_fire_department,
                  color: Colors.deepOrange,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  value: '$mastered/$total',
                  label: 'Kartu dikuasai',
                  icon: Icons.verified_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  value:
                      withData.isEmpty ? '—' : '${(accuracy * 100).round()}%',
                  label: 'Akurasi kuis',
                  icon: Icons.track_changes,
                  color: Colors.indigo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Aksi cepat', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          BigActionButton(
            icon: Icons.shuffle,
            label: 'Kuis campuran',
            subtitle: '15 soal acak dari semua mata kuliah',
            onTap: () {
              final pool = [...state.allQuizzes]..shuffle();
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => QuizPlayScreen(
                  quizzes: pool.take(15).toList(),
                  subjectId: '',
                  mode: 'campuran',
                  title: 'Kuis campuran',
                ),
              ));
            },
          ),
          const SizedBox(height: 8),
          BigActionButton(
            icon: Icons.calculate_outlined,
            label: 'Latihan soal hitungan',
            subtitle: 'Langkah penyelesaian dibuka bertahap',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const WorkedListScreen()),
            ),
          ),
          const SizedBox(height: 8),
          BigActionButton(
            icon: Icons.record_voice_over_outlined,
            label: 'Jelaskan dengan kata sendiri',
            subtitle: 'Teknik Feynman untuk cek pemahaman',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const FeynmanListScreen()),
            ),
          ),
          const SizedBox(height: 8),
          BigActionButton(
            icon: Icons.edit_note,
            label: 'Kartu & soal buatan saya',
            subtitle: 'Tambah materi sendiri',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MyContentScreen()),
            ),
          ),
          const SizedBox(height: 20),
          SectionCard(
            title: 'TOPIK TERLEMAH',
            child: weak.isEmpty
                ? Text(
                    'Belum ada data kuis. Kerjakan satu kuis untuk melihat '
                    'topik yang perlu diperkuat.',
                    style: theme.textTheme.bodySmall,
                  )
                : Column(
                    children: [
                      for (final s in weak)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Expanded(child: Text(s.name)),
                              InfoChip(
                                text:
                                    '${(state.accuracyOf(s.id) * 100).round()}%',
                                color: Colors.redAccent,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'TIPS BELAJAR',
            child: Text(tip, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

const List<String> kTips = [
  'Ulangi kartu di hari yang sama beberapa jam kemudian untuk menahan lupa.',
  'Saat membaca rumus, sebutkan arti tiap simbol dan satuannya.',
  'Coba jelaskan konsep ke teman (atau ke diri sendiri) tanpa melihat catatan.',
  'Kerjakan soal hitungan sampai selesai, jangan berhenti di rumus.',
  'Selalu tulis satuan di setiap langkah; ini penyebab nilai hilang paling umum.',
  'Bagi sesi jadi 20-25 menit, lalu istirahat 5 menit.',
  'Tulis ulang rumus dari ingatan, lalu cocokkan dengan lembar rumus.',
];
