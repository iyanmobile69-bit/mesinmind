// Pencarian global: kartu, rumus, soal, dan catatan sekaligus.
import 'package:flutter/material.dart';

import '../app.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/math_text.dart';
import '../widgets/stat_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  void _open(SearchHit hit) {
    final state = AppScope.of(context);
    Widget body;
    String title = hit.kind;
    if (hit.cardId != null) {
      final card = state.cardById(hit.cardId!);
      title = 'Kartu';
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MathText(card?.front ?? '',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const Divider(height: 20),
          MathText(card?.back ?? ''),
        ],
      );
    } else if (hit.formulaId != null) {
      final f = state.allFormulas.firstWhere((e) => e.id == hit.formulaId);
      title = 'Rumus';
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MathBlock(f.latex, size: 20),
          const SizedBox(height: 8),
          MathText(f.description),
          if (f.units.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: InfoChip(text: 'Satuan: ${f.units}'),
            ),
        ],
      );
    } else if (hit.quizId != null) {
      final q = state.quizById(hit.quizId!);
      title = 'Soal';
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MathText(q?.question ?? ''),
          const SizedBox(height: 8),
          MathText('Pembahasan: ${q?.explanation ?? ''}',
              style: const TextStyle(fontSize: 13)),
        ],
      );
    } else {
      title = 'Catatan';
      var text = 'Catatan tidak ditemukan.';
      for (final n in state.data.notes) {
        if (n.topic == hit.title && n.subjectId == hit.subjectId) {
          text = n.text;
          break;
        }
      }
      body = MathText(text);
    }

    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final hits = state.search(_query);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Cari kartu, rumus, soal, catatan...',
            border: InputBorder.none,
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
      ),
      body: _query.trim().length < 2
          ? const EmptyState(
              icon: Icons.search,
              text: 'Ketik minimal 2 huruf untuk mencari.',
            )
          : hits.isEmpty
              ? const EmptyState(
                  icon: Icons.search_off,
                  text: 'Tidak ada hasil.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: hits.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final h = hits[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: MathText(
                        h.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(h.subtitle),
                      leading: Icon(_iconFor(h.kind)),
                      trailing: InfoChip(text: h.kind),
                      onTap: () => _open(h),
                    );
                  },
                ),
    );
  }

  IconData _iconFor(String kind) {
    switch (kind) {
      case 'Rumus':
        return Icons.functions;
      case 'Soal':
        return Icons.quiz_outlined;
      case 'Catatan':
        return Icons.sticky_note_2_outlined;
      default:
        return Icons.style_outlined;
    }
  }
}
