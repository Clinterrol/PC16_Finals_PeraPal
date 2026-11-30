import 'package:flutter/material.dart';
import '../models/category.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'app_card.dart';

// Shows how much of a category's monthly budget is used.
// Green = fine, yellow = close to the limit (80%+), red = over budget.
class BudgetBar extends StatelessWidget {
  final Category category;
  final double spent;
  final double limit;
  final VoidCallback? onTap;

  const BudgetBar({
    super.key,
    required this.category,
    required this.spent,
    required this.limit,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = limit <= 0 ? 0.0 : spent / limit;
    final color = ratio >= 1
        ? AppColors.expense
        : ratio >= 0.8
            ? AppColors.warning
            : AppColors.primary;
    final message = spent > limit
        ? '${peso(spent - limit, decimals: false)} over budget'
        : '${peso(limit - spent, decimals: false)} left';

    return AppCard(
      onTap: onTap,
      child: Column(
        children: [
          Row(
            children: [
              Icon(category.icon, color: category.color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(category.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16)),
              ),
              Text(
                '${peso(spent, decimals: false)} / ${peso(limit, decimals: false)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 600),
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 10,
                backgroundColor: color.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(message,
                style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
