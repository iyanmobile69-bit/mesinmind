// Lembar rumus: cari, filter per mata kuliah, bookmark, dan daftar satuan SI.
import 'package:flutter/material.dart';

import '../app.dart';
import '../models/content_models.dart';
import '../theme.dart';
import '../widgets/math_text.dart';
import '../widgets/stat_tile.dart';

class FormulasScreen extends StatefulWidget {
  const FormulasScreen({super.key});

  @override
  State<FormulasScreen> createState() => _FormulasScreenState();
}

class _FormulasScreenState extends State<FormulasScreen> {
  String _query = '';
  String? _subjectId;
  bool _bookmarksOnly = false;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);

    final formulas = state.allFormulas.where((f) {
      if (_subjectId != null && f.subjectId != _subjectId) return false;
      if (_bookmarksOnly && !state.isBookmarked(f.id)) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return f.name.toLowerCase().contains(q) ||
          f.description.toLowerCase().contains(q) ||
          f.latex.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Lembar Rumus')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari rumus (mis. tegangan, entalpi, Reynolds)',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _query = ''),
                      ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _chip(
                  label: 'Bookmark',
                  selected: _bookmarksOnly,
                  icon: Icons.bookmark,
                  onTap: () =>
                      setState(() => _bookmarksOnly = !_bookmarksOnly),
                ),
                _chip(
                  label: 'Semua',
                  selected: _subjectId == null,
                  onTap: () => setState(() => _subjectId = null),
                ),
                for (final s in state.subjects)
                  _chip(
                    label: s.name,
                    selected: _subjectId == s.id,
                    onTap: () => setState(
                        () => _subjectId = _subjectId == s.id ? null : s.id),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                if (formulas.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      _bookmarksOnly
                          ? 'Belum ada rumus yang di-bookmark.'
                          : 'Tidak ada rumus yang cocok.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                for (final f in formulas)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _FormulaCard(formula: f),
                  ),
                const SizedBox(height: 8),
                _UnitsSection(subjectId: _subjectId),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        avatar: icon == null ? null : Icon(icon, size: 16),
      ),
    );
  }
}

/// Satu kartu rumus: nama, rumus, keterangan, satuan, tombol bookmark.
class _FormulaCard extends StatelessWidget {
  const _FormulaCard({required this.formula});

  final Formula formula;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final marked = state.isBookmarked(formula.id);

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formula.name,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(state.subjectName(formula.subjectId),
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              IconButton(
                tooltip: marked ? 'Hapus bookmark' : 'Simpan ke bookmark',
                onPressed: () => state.toggleBookmark(formula.id),
                icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            alignment: Alignment.center,
            child: MathBlock(formula.latex, size: 20),
          ),
          if (formula.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            MathText(formula.description, style: theme.textTheme.bodySmall),
          ],
          if (formula.units.isNotEmpty) ...[
            const SizedBox(height: 8),
            InfoChip(text: 'Satuan: ${formula.units}', color: Colors.indigo),
          ],
        ],
      ),
    );
  }
}

/// Daftar satuan SI (per mata kuliah atau semua).
class _UnitsSection extends StatelessWidget {
  const _UnitsSection({this.subjectId});

  final String? subjectId;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final subjects = state.subjects
        .where((s) => s.units.isNotEmpty)
        .where((s) => subjectId == null || s.id == subjectId)
        .toList();
    if (subjects.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text('Daftar satuan SI', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          'Satuan pokok SI: meter (m), kilogram (kg), sekon (s), ampere (A), '
          'kelvin (K), mol (mol), kandela (cd).',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        for (final s in subjects)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              decoration: BoxDecoration(
                color:
                    theme.colorScheme.surfaceContainerHighest.withOpacity(0.4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ExpansionTile(
                shape: const Border(),
                title: Text(s.name, style: theme.textTheme.titleSmall),
                childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                children: [
                  for (final u in s.units)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 90,
                            child: Text(u.symbol,
                                style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w700)),
                          ),
                          Expanded(
                            child: Text(
                              '${u.quantity} — ${u.unit}'
                              '${u.note.isEmpty ? '' : ' (${u.note})'}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
