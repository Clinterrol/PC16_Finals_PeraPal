import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/finance_provider.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/budget_bar.dart';
import '../widgets/budget_sheet.dart';
import '../widgets/empty_state.dart';

class BudgetsTab extends StatelessWidget {
  const BudgetsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final fin = context.watch<FinanceProvider>();
    final scheme = Theme.of(context).colorScheme;
    final budgets = fin.budgets;

    // Totals across all budgeted categories.
    final totalLimit = budgets.values.fold(0.0, (a, b) => a + b);
    final totalSpent =
        budgets.keys.fold(0.0, (sum, id) => sum + fin.spentThisMonth(id));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      children: [
        const Text('Budgets',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        Text(
          '${monthName(DateTime.now())} ${DateTime.now().year}',
          style: TextStyle(color: scheme.onSurface.withValues(alpha: 0.6)),
        ),
        const SizedBox(height: 16),

        if (budgets.isNotEmpty)
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Spent so far'),
                      Text(
                        peso(totalSpent, decimals: false),
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Total budget'),
                    Text(
                      peso(totalLimit, decimals: false),
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ],
            ),
          ),

        SizedBox(
          width: double.infinity,
          child: FilledButton.tonalIcon(
            onPressed: () => BudgetSheet.show(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Set a budget'),
          ),
        ),
        const SizedBox(height: 16),

        if (budgets.isEmpty)
          const EmptyState(
            icon: Icons.savings_rounded,
            message: 'No budgets yet.\nSet a monthly limit for food, load, or gala!',
          ),

        ...budgets.entries.map((entry) {
          final category = Categories.byId(entry.key);
          return Dismissible(
            key: ValueKey('budget_${entry.key}'),
            direction: DismissDirection.endToStart,
            background: Container(
              margin: const EdgeInsets.only(bottom: 12),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              decoration: BoxDecoration(
                color: AppColors.expense,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(Icons.delete_rounded, color: Colors.white),
            ),
            onDismissed: (_) {
              final oldLimit = entry.value;
              fin.removeBudget(entry.key);
              ScaffoldMessenger.of(context)
                ..clearSnackBars()
                ..showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text('${category.name} budget removed'),
                    action: SnackBarAction(
                      label: 'UNDO',
                      onPressed: () => fin.setBudget(entry.key, oldLimit),
                    ),
                  ),
                );
            },
            child: BudgetBar(
              category: category,
              spent: fin.spentThisMonth(entry.key),
              limit: entry.value,
              // Tap a budget to edit its limit.
              onTap: () => BudgetSheet.show(context, categoryId: entry.key),
            ),
          );
        }),
      ],
    );
  }
}
