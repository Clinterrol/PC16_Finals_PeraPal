import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/txn.dart';
import '../providers/finance_provider.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/transaction_tile.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  String _query = '';
  int _filter = 0; // 0 = All, 1 = Income, 2 = Expense
  final _filters = ['All', 'Income', 'Expense'];

  // Applies the search text and the filter chip.
  List<Txn> _visible(List<Txn> all) {
    return all.where((t) {
      if (_filter == 1 && t.isExpense) return false;
      if (_filter == 2 && !t.isExpense) return false;
      if (_query.isNotEmpty) {
        final text =
            '${t.note} ${Categories.byId(t.categoryId).name}'.toLowerCase();
        if (!text.contains(_query.toLowerCase())) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final fin = context.watch<FinanceProvider>();
    final scheme = Theme.of(context).colorScheme;
    final all = fin.transactions;
    final shown = _visible(all);

    // Build the list with a header each time the day changes.
    final children = <Widget>[];
    DateTime? lastDay;
    for (final t in shown) {
      final day = DateTime(t.date.year, t.date.month, t.date.day);
      if (lastDay == null || day != lastDay) {
        children.add(Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 8),
          child: Text(
            dayLabel(t.date),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: scheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ));
        lastDay = day;
      }
      children.add(
        Dismissible(
          key: ValueKey(t.id),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.only(bottom: 10),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            decoration: BoxDecoration(
              color: AppColors.expense,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.delete_rounded, color: Colors.white),
          ),
          onDismissed: (_) {
            fin.deleteTxn(t.id);
            ScaffoldMessenger.of(context)
              ..clearSnackBars()
              ..showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  content: const Text('Transaction deleted'),
                  action: SnackBarAction(
                    label: 'UNDO',
                    onPressed: () => fin.addTxn(t),
                  ),
                ),
              );
          },
          child: TransactionTile(
            txn: t,
            walletName: fin.walletById(t.walletId)?.name ?? 'Deleted wallet',
            onTap: () => Navigator.pushNamed(context, '/add', arguments: t),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      children: [
        const Text('History',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => _query = v.trim()),
          decoration: InputDecoration(
            hintText: 'Search notes or categories',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: scheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: List.generate(_filters.length, (i) {
            return ChoiceChip(
              label: Text(_filters[i]),
              selected: _filter == i,
              onSelected: (_) {
                HapticFeedback.selectionClick();
                setState(() => _filter = i);
              },
            );
          }),
        ),
        if (shown.isEmpty)
          EmptyState(
            icon: Icons.search_off_rounded,
            message: all.isEmpty
                ? 'No transactions yet.'
                : 'No transactions match your search.',
          )
        else
          ...children,
      ],
    );
  }
}
