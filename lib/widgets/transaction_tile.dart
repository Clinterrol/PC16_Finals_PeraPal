import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/txn.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';

// One row in a list of transactions.
class TransactionTile extends StatelessWidget {
  final Txn txn;
  final String walletName;
  final VoidCallback? onTap;

  const TransactionTile({
    super.key,
    required this.txn,
    required this.walletName,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final category = Categories.byId(txn.categoryId);
    final amountColor = txn.isExpense ? AppColors.expense : AppColors.income;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: category.color.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(category.icon, color: category.color),
        ),
        title: Text(
          txn.note.isEmpty ? category.name : txn.note,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text('${category.name} • $walletName'),
        trailing: Text(
          '${txn.isExpense ? '-' : '+'}${peso(txn.amount)}',
          style: TextStyle(
            color: amountColor,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
