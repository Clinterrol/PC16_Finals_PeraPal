import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';

// Seven small bars showing spending for each of the last 7 days.
class WeeklyBars extends StatelessWidget {
  final List<MapEntry<DateTime, double>> days;

  const WeeklyBars({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxValue = days.fold<double>(0, (m, e) => e.value > m ? e.value : m);

    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: days.map((e) {
          final fraction = maxValue <= 0 ? 0.0 : e.value / maxValue;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (e.value > 0)
                  Text(
                    e.value >= 1000
                        ? '${(e.value / 1000).toStringAsFixed(1)}k'
                        : e.value.toStringAsFixed(0),
                    style: const TextStyle(fontSize: 10),
                  ),
                const SizedBox(height: 4),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: fraction),
                  duration: const Duration(milliseconds: 600),
                  builder: (context, value, _) => Container(
                    width: 22,
                    height: 4 + value * 90, // minimum 4px so empty days still show
                    decoration: BoxDecoration(
                      color: e.value > 0
                          ? AppColors.primary
                          : scheme.outlineVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(weekdayLetter(e.key),
                    style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurface.withValues(alpha: 0.6))),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
