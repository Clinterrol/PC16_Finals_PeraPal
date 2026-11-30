import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/finance_provider.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/donut_chart.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import '../widgets/weekly_bars.dart';

class StatsTab extends StatelessWidget {
  const StatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final fin = context.watch<FinanceProvider>();
    final scheme = Theme.of(context).colorScheme;

    // Spending this month, biggest category first.
    final byCategory = fin.spendingByCategory().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final totalSpent = fin.monthExpense;
    final net = fin.monthIncome - fin.monthExpense;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      children: [
        const Text('Stats',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        Text(
          '${monthName(DateTime.now())} ${DateTime.now().year}',
          style: TextStyle(color: scheme.onSurface.withValues(alpha: 0.6)),
        ),
        const SizedBox(height: 16),

        // ---------- Income / expense / net ----------
        Row(
          children: [
            Expanded(
              child: _MiniTile(
                label: 'Income',
                value: peso(fin.monthIncome, decimals: false),
                color: AppColors.income,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MiniTile(
                label: 'Spent',
                value: peso(fin.monthExpense, decimals: false),
                color: AppColors.expense,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MiniTile(
                label: 'Net',
                value: peso(net, decimals: false),
                color: net >= 0 ? AppColors.primary : AppColors.expense,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ---------- Donut chart ----------
        const SectionHeader(title: 'Where your money went'),
        if (byCategory.isEmpty)
          const EmptyState(
            icon: Icons.pie_chart_rounded,
            message: 'No spending this month yet.',
          )
        else ...[
          Center(
            child: DonutChart(
              values: byCategory.map((e) => e.value).toList(),
              colors:
                  byCategory.map((e) => Categories.byId(e.key).color).toList(),
              centerLabel: 'Spent',
              centerValue: peso(totalSpent, decimals: false),
            ),
          ),
          const SizedBox(height: 16),
          // Legend: colour dot, name, amount, percent.
          ...byCategory.map((e) {
            final c = Categories.byId(e.key);
            final percent = totalSpent == 0 ? 0 : e.value / totalSpent * 100;
            return AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration:
                        BoxDecoration(color: c.color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(c.name,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  Text(peso(e.value, decimals: false),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 44,
                    child: Text(
                      '${percent.toStringAsFixed(0)}%',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                          color: scheme.onSurface.withValues(alpha: 0.6)),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
        const SizedBox(height: 12),

        // ---------- Last 7 days ----------
        const SectionHeader(title: 'Last 7 days'),
        AppCard(child: WeeklyBars(days: fin.last7DaysSpending())),
      ],
    );
  }
}

class _MiniTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniTile(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(color: scheme.onSurface.withValues(alpha: 0.7))),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w900, color: color)),
          ),
        ],
      ),
    );
  }
}
