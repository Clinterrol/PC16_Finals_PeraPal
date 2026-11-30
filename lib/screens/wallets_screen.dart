import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';

class WalletsScreen extends StatelessWidget {
  const WalletsScreen({super.key});

  void _confirmDelete(BuildContext context, String id, String name) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete "$name"?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              // deleteWallet returns an error message when it is not allowed.
              final error = context.read<FinanceProvider>().deleteWallet(id);
              Navigator.pop(dialogContext);
              if (error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(behavior: SnackBarBehavior.floating, content: Text(error)),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fin = context.watch<FinanceProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('My wallets')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const _AddWalletDialog(),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New wallet'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          ...fin.wallets.map((w) {
            final color = Color(w.colorValue);
            return AppCard(
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.account_balance_wallet_rounded, color: color),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(w.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16)),
                        Text(peso(fin.balanceOf(w.id)),
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => _confirmDelete(context, w.id, w.name),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// Small form dialog for creating a wallet.
class _AddWalletDialog extends StatefulWidget {
  const _AddWalletDialog();

  @override
  State<_AddWalletDialog> createState() => _AddWalletDialogState();
}

class _AddWalletDialogState extends State<_AddWalletDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _balanceCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final balanceText = _balanceCtrl.text.replaceAll(',', '').trim();
    final starting = balanceText.isEmpty ? 0.0 : double.parse(balanceText);
    context.read<FinanceProvider>().addWallet(_nameCtrl.text.trim(), starting);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New wallet'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Name (e.g. Maya, BDO)'),
              validator: (v) {
                final text = (v ?? '').trim();
                if (text.isEmpty) return 'Enter a name';
                if (text.length > 20) return 'Max 20 characters';
                if (context.read<FinanceProvider>().walletNameTaken(text)) {
                  return 'You already have a wallet with that name';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _balanceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Starting balance (optional)',
                prefixText: '₱ ',
              ),
              validator: (v) {
                final text = (v ?? '').replaceAll(',', '').trim();
                if (text.isEmpty) return null; // optional
                final n = double.tryParse(text);
                if (n == null) return 'Numbers only, please';
                if (n < 0) return 'Cannot be negative';
                if (n > 10000000) return 'That seems too big';
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Create')),
      ],
    );
  }
}
