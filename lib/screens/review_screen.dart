// Sesi flashcard dengan penilaian SM-2: Lupa / Sulit / Bagus / Mudah.
import 'package:flutter/material.dart' hide Card;

import '../app.dart';
import '../models/content_models.dart';
import '../srs/sm2.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/math_text.dart';
import '../widgets/stat_tile.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({
    super.key,
    this.subjectId,
    this.subjectName,
    this.dueOnly = true,
    this.limit,
  });

  final String? subjectId;
  final String? subjectName;
  final bool dueOnly;
  final int? limit;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  List<Card> _queue = [];
  int _pos = 0;
  bool _revealed = false;
  bool _built = false;
  int _reviewed = 0;
  final Map<Rating, int> _counts = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_built) return;
    _built = true;
    final state = AppScope.of(context);
    List<Card> list;
    if (widget.dueOnly) {
      list = state.dueCards(subjectId: widget.subjectId, limit: widget.limit);
    } else {
      list = [...state.allCards.where(
            (c) => widget.subjectId == null || c.subjectId == widget.subjectId,
          )]
        ..shuffle();
    }
    if (widget.limit != null && list.length > widget.limit!) {
      list = list.sublist(0, widget.limit!);
    }
    // Ditugaskan langsung (tanpa setState) karena build akan segera berjalan.
    _queue = list;
  }

  Future<void> _rate(Rating r) async {
    final state = AppScope.of(context);
    final card = _queue[_pos];
    await state.rateCard(card, r);
    if (!mounted) return;
    _counts[r] = (_counts[r] ?? 0) + 1;
    setState(() {
      _reviewed++;
      _revealed = false;
      _pos++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);

    if (_queue.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Review')),
        body: EmptyState(
          icon: Icons.done_all,
          text: 'Tidak ada kartu yang perlu diulang sekarang.\n'
              'Kembali besok, atau latih kartu acak.',
          action: FilledButton(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => ReviewScreen(
                  subjectId: widget.subjectId,
                  dueOnly: false,
                  limit: widget.limit ?? 20,
                ),
              ),
            ),
            child: const Text('Latih 20 kartu acak'),
          ),
        ),
      );
    }

    if (_pos >= _queue.length) return _summary(context, state);
    final card = _queue[_pos];
    final intervalPreview = <Rating, int>{
      for (final r in Rating.values)
        r: applySm2(state.reviewOf(card.id), r, DateTime.now()).intervalDays,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subjectName ?? 'Review hari ini'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_pos + 1}/${_queue.length}',
                style: theme.textTheme.titleSmall,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: _queue.isEmpty ? 0 : (_pos + 1) / _queue.length,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      InfoChip(text: state.subjectName(card.subjectId)),
                      if (card.needsVerify)
                        const InfoChip(
                          text: 'perlu verifikasi',
                          color: Colors.orange,
                          icon: Icons.help_outline,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'PERTANYAAN',
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 6),
                  MathText(
                    card.front,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                    mathScale: 1.15,
                  ),
                  const SizedBox(height: 20),
                  if (!_revealed)
                    Center(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.visibility_outlined),
                        label: const Text('Tampilkan jawaban'),
                        onPressed: () => setState(() => _revealed = true),
                      ),
                    )
                  else
                    SectionCard(
                      title: 'JAWABAN',
                      child: MathText(
                        card.back,
                        style: theme.textTheme.bodyLarge,
                        mathScale: 1.2,
                      ),
                    ),
                  const SizedBox(height: 12),
                  if (_revealed)
                    Text(
                      'Jujur menilai diri membuat jadwal ulangan lebih akurat.',
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Row(
                children: [
                  for (final r in Rating.values)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: _RatingButton(
                          rating: r,
                          intervalDays: intervalPreview[r] ?? 1,
                          enabled: _revealed,
                          onTap: () => _rate(r),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summary(BuildContext context, AppState state) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sesi selesai')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.celebration_outlined,
                  size: 56, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              Text('$_reviewed kartu selesai diulang',
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              for (final r in Rating.values)
                if ((_counts[r] ?? 0) > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('${ratingLabel(r)}: ${_counts[r]} kartu'),
                  ),
              const SizedBox(height: 12),
              Text(
                'Streak kamu sekarang ${state.currentStreak} hari. '
                'Jadwal ulangan sudah diperbarui otomatis.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({
    required this.rating,
    required this.intervalDays,
    required this.enabled,
    required this.onTap,
  });

  final Rating rating;
  final int intervalDays;
  final bool enabled;
  final VoidCallback onTap;

  Color _color() {
    switch (rating) {
      case Rating.forgot:
        return Colors.redAccent;
      case Rating.hard:
        return Colors.orange;
      case Rating.good:
        return Colors.teal;
      case Rating.easy:
        return Colors.indigo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _color();
    // Tanpa tinggi tetap: tombol boleh tumbuh bila pengguna memperbesar font.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: OutlinedButton(
        onPressed: enabled ? onTap : null,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          backgroundColor: enabled ? c.withOpacity(0.10) : null,
          side: BorderSide(color: enabled ? c : Colors.grey.shade400),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              ratingLabel(rating),
              style: TextStyle(
                color: enabled ? c : null,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            Text(
              intervalDays <= 1 ? 'besok' : '$intervalDays hari',
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
