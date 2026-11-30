import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../widgets/balance_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/wallet_card.dart';

class HomeTab extends StatelessWidget {
  final VoidCallback onSeeAll; // switches the shell to the History tab

  const HomeTab({super.key, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    // watch() rebuilds this tab whenever the data changes.
    final fin = context.watch<FinanceProvider>();
    final recent = fin.transactions.take(5).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      children: [
        // ---------- Top bar ----------
        Row(
          children: [
            const Expanded(
              child: Text('PeraPal',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            ),
            IconButton(
              icon: const Icon(Icons.settings_rounded),
              onPressed: () => Navigator.pushNamed(context, '/settings'),
            ),
          ],
        ),
        const SizedBox(height: 8),

        BalanceCard(
          total: fin.totalBalance,
          income: fin.monthIncome,
          expense: fin.monthExpense,
        ),
        const SizedBox(height: 12),

        // ---------- Wallets ----------
        SectionHeader(
          title: 'My wallets',
          actionLabel: 'Manage',
          onAction: () => Navigator.pushNamed(context, '/wallets'),
        ),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: fin.wallets.length,
            separatorBuilder: (_, index) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final w = fin.wallets[i];
              return WalletCard(wallet: w, balance: fin.balanceOf(w.id));
            },
          ),
        ),
        const SizedBox(height: 12),

        // ---------- Recent transactions ----------
        SectionHeader(
          title: 'Recent',
          actionLabel: 'See all',
          onAction: onSeeAll,
        ),
        if (recent.isEmpty)
          const EmptyState(
            icon: Icons.receipt_long_rounded,
            message: 'No transactions yet.\nTap "Add" to log your first one!',
          )
        else
          ...recent.map(
            (t) => TransactionTile(
              txn: t,
              walletName: fin.walletById(t.walletId)?.name ?? 'Deleted wallet',
              // Tapping opens the same form in edit mode.
              onTap: () => Navigator.pushNamed(context, '/add', arguments: t),
            ),
          ),
      ],
    );
  }
}
