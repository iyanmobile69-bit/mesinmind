// Grafik aktivitas sederhana tanpa dependensi (7 atau 30 hari terakhir).
import 'package:flutter/material.dart';

class ActivityChart extends StatelessWidget {
  const ActivityChart({
    super.key,
    required this.values,
    this.labels,
    this.height = 110,
  });

  final List<int> values;
  final List<String>? labels;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    var maxValue = 1;
    for (final v in values) {
      if (v > maxValue) maxValue = v;
    }
    return Column(
      children: [
        SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final v in values)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.5),
                    child: Tooltip(
                      message: '$v aktivitas',
                      child: Container(
                        height: v == 0 ? 3 : (v / maxValue) * height,
                        decoration: BoxDecoration(
                          color: v == 0
                              ? scheme.outlineVariant.withOpacity(0.5)
                              : scheme.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (labels != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              for (final l in labels!)
                Expanded(
                  child: Text(
                    l,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 9,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
