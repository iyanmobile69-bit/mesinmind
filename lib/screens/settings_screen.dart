// Pengaturan: tema, ukuran font, pengingat harian, backup/restore.
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../app.dart';
import '../services/notifications.dart';
import '../theme.dart';
import '../utils/dates.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _export(BuildContext context) async {
    final state = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final path = await state.exportToTempFile();
      await Share.shareXFiles([XFile(path)], text: 'Backup data MesinMind');
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal ekspor: $e')));
    }
  }

  Future<void> _import(BuildContext context) async {
    final state = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      final path = picked?.files.single.path;
      if (path == null) return;
      final raw = await File(path).readAsString();
      await state.importJson(raw);
      messenger.showSnackBar(
        const SnackBar(content: Text('Backup berhasil dipulihkan.')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal impor: $e')));
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final state = AppScope.of(context);
    final s = state.data.settings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: s.reminderHour, minute: s.reminderMinute),
    );
    if (picked == null) return;
    await state.updateSettings(
      s.copyWith(reminderHour: picked.hour, reminderMinute: picked.minute),
    );
    if (s.reminderEnabled) {
      await Notifications.scheduleDaily(picked.hour, picked.minute);
    }
  }
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final s = state.data.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'TAMPILAN',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'system', label: Text('Sistem')),
                    ButtonSegment(value: 'light', label: Text('Terang')),
                    ButtonSegment(value: 'dark', label: Text('Gelap')),
                  ],
                  selected: {s.themeMode},
                  onSelectionChanged: (v) =>
                      state.updateSettings(s.copyWith(themeMode: v.first)),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.format_size),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Slider(
                        value: s.fontScale,
                        min: 0.9,
                        max: 1.4,
                        divisions: 5,
                        label: '${(s.fontScale * 100).round()}%',
                        onChanged: (v) =>
                            state.updateSettings(s.copyWith(fontScale: v)),
                      ),
                    ),
                    Text('${(s.fontScale * 100).round()}%'),
                  ],
                ),
                Text(
                  'Ukuran teks seluruh aplikasi. Perbesar bila sulit dibaca.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'PENGINGAT BELAJAR',
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Pengingat harian'),
                  subtitle: Text(
                    'Setiap hari pukul '
                    '${formatClock(s.reminderHour, s.reminderMinute)}',
                  ),
                  value: s.reminderEnabled,
                  onChanged: (on) async {
                    if (on) {
                      await Notifications.requestPermission();
                      await Notifications.scheduleDaily(
                          s.reminderHour, s.reminderMinute);
                    } else {
                      await Notifications.cancelDaily();
                    }
                    await state.updateSettings(
                      s.copyWith(reminderEnabled: on),
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.schedule),
                  title: const Text('Jam pengingat'),
                  trailing: Text(formatClock(s.reminderHour, s.reminderMinute)),
                  onTap: () => _pickTime(context),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Tes notifikasi'),
                    onPressed: () async {
                      await Notifications.requestPermission();
                      await Notifications.showTest();
                    },
                  ),
                ),
                Text(
                  'Jika pengingat tidak muncul, buka Pengaturan Android - '
                  'Aplikasi - MesinMind - Notifikasi dan izinkan.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'BACKUP & RESTORE',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Semua data (progres, catatan, kartu buatan sendiri) '
                  'disimpan di HP. Buat backup rutin agar aman.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.ios_share),
                    label: const Text('Ekspor backup (JSON)'),
                    onPressed: () => _export(context),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.file_open_outlined),
                    label: const Text('Impor dari file backup'),
                    onPressed: () => _import(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'TENTANG',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MesinMind 1.0.0', style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  '${state.subjects.length} mata kuliah, '
                  '${state.allCards.length} kartu, '
                  '${state.allQuizzes.length} soal',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Aplikasi belajar offline untuk mahasiswa Teknik Mesin. '
                  'Tanpa login, tanpa server, tanpa iklan. Konten awal ringkas; '
                  'selalu cek ulang dengan buku/dosen, terutama materi '
                  'bertanda "perlu verifikasi".',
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
