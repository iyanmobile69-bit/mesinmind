// Mode Feynman: jelaskan konsep dengan kata sendiri lalu bandingkan.
import 'package:flutter/material.dart';

import '../app.dart';
import '../models/content_models.dart';
import '../theme.dart';
import '../widgets/math_text.dart';
import '../widgets/stat_tile.dart';

/// Daftar konsep Feynman dari semua mata kuliah.
class FeynmanListScreen extends StatelessWidget {
  const FeynmanListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final subjects = state.subjects.where((s) => s.feynman.isNotEmpty).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Jelaskan dengan kata sendiri')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Teknik Feynman: tulis penjelasan sesederhana mungkin seolah '
            'mengajar teman. Kalau ada bagian yang macet, berarti di situ '
            'pemahamanmu masih bolong.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          for (final s in subjects) ...[
            Text(s.name, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            for (final p in s.feynman)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: BigActionButton(
                  icon: state.feynmanEntry(p.id) == null
                      ? Icons.edit_outlined
                      : Icons.check_circle_outline,
                  label: p.concept,
                  subtitle: state.feynmanEntry(p.id) == null
                      ? 'Belum dijelaskan'
                      : 'Sudah dijelaskan',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => FeynmanDetailScreen(prompt: p),
                  )),
                ),
              ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class FeynmanDetailScreen extends StatefulWidget {
  const FeynmanDetailScreen({super.key, required this.prompt});

  final FeynmanPrompt prompt;

  @override
  State<FeynmanDetailScreen> createState() => _FeynmanDetailScreenState();
}

class _FeynmanDetailScreenState extends State<FeynmanDetailScreen> {
  late final TextEditingController _ctrl;
  bool _showRef = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_saved) {
      final entry = AppScope.of(context).feynmanEntry(widget.prompt.id);
      if (entry != null && _ctrl.text.isEmpty) _ctrl.text = entry.text;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await AppScope.of(context)
        .saveFeynman(widget.prompt.id, _ctrl.text.trim());
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Penjelasanmu tersimpan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final p = widget.prompt;
    return Scaffold(
      appBar: AppBar(title: const Text('Mode Feynman')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'KONSEP',
            child: MathText(
              p.concept,
              style: t.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
              mathScale: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            maxLines: 10,
            decoration: const InputDecoration(
              labelText: 'Penjelasanmu (bahasa sendiri)',
              hintText: 'Apa itu? Kenapa penting? Bagaimana cara pakainya? '
                  'Sebutkan satu contoh.',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            onChanged: (_) => setState(() => _saved = false),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Simpan'),
                  onPressed: _ctrl.text.trim().isEmpty ? null : _save,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: Icon(_showRef ? Icons.visibility_off : Icons.compare),
                  label: Text(_showRef ? 'Sembunyikan' : 'Bandingkan'),
                  onPressed: () => setState(() => _showRef = !_showRef),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_showRef)
            SectionCard(
              title: 'PENJELASAN REFERENSI',
              child: MathText(
                p.reference,
                style: t.textTheme.bodyMedium?.copyWith(height: 1.5),
                mathScale: 1.15,
              ),
            )
          else
            Text(
              'Tulis dulu tanpa melihat referensi. Setelah itu tekan '
              '"Bandingkan" untuk mengecek bagian yang terlewat.',
              style: t.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}
