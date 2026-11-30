import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/txn.dart';
import '../providers/finance_provider.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';

// One form for both adding and editing a transaction.
// If a Txn is passed as a route argument, the form opens in edit mode.
class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  bool _isExpense = true;
  String _categoryId = Categories.expense.first.id;
  String? _walletId;
  DateTime _date = DateTime.now();
  Txn? _editing;
  bool _ready = false;

  // Route arguments are only available here, not in initState.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    final fin = context.read<FinanceProvider>();
    if (args is Txn) {
      // Edit mode: fill the form with the existing transaction.
      _editing = args;
      _isExpense = args.isExpense;
      _categoryId = args.categoryId;
      _walletId = args.walletId;
      _date = args.date;
      _amountCtrl.text = args.amount.toStringAsFixed(2);
      _noteCtrl.text = args.note;
    } else {
      _walletId = fin.wallets.isNotEmpty ? fin.wallets.first.id : null;
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  // Checks the amount: filled, a number, positive, not huge, and an expense
  // can never be more than the money left in the chosen wallet.
  String? _validateAmount(String? value) {
    final text = (value ?? '').replaceAll(',', '').trim();
    if (text.isEmpty) return 'Enter an amount';
    final n = double.tryParse(text);
    if (n == null) return 'Numbers only, please';
    if (n <= 0) return 'Amount must be more than ₱0';
    if (n > 1000000) return 'That seems too big (max ₱1,000,000)';
    if (_isExpense && _walletId != null) {
      final fin = context.read<FinanceProvider>();
      final available = fin.balanceOf(_walletId!, excludeTxnId: _editing?.id);
      if (n > available) {
        final name = fin.walletById(_walletId!)?.name ?? 'wallet';
        return 'Not enough in $name (${peso(available)} left)';
      }
    }
    return null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(), // no dates in the future
    );
    if (picked != null) {
      final now = DateTime.now();
      setState(() {
        _date = DateTime(picked.year, picked.month, picked.day, now.hour, now.minute);
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.heavyImpact();
      return;
    }
    if (_walletId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create a wallet first.')),
      );
      return;
    }

    final txn = Txn(
      id: _editing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      amount: double.parse(_amountCtrl.text.replaceAll(',', '').trim()),
      isExpense: _isExpense,
      categoryId: _categoryId,
      walletId: _walletId!,
      date: _date,
      note: _noteCtrl.text.trim(),
    );

    final fin = context.read<FinanceProvider>();
    if (_editing == null) {
      fin.addTxn(txn);
    } else {
      fin.updateTxn(txn);
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(_editing == null ? 'Transaction added!' : 'Transaction updated!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fin = context.watch<FinanceProvider>();
    final scheme = Theme.of(context).colorScheme;
    final categories = _isExpense ? Categories.expense : Categories.income;
    final accent = _isExpense ? AppColors.expense : AppColors.income;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing == null ? 'New transaction' : 'Edit transaction'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ---------- Expense / Income toggle ----------
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true,
                    label: Text('Expense'),
                    icon: Icon(Icons.arrow_upward_rounded),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text('Income'),
                    icon: Icon(Icons.arrow_downward_rounded),
                  ),
                ],
                selected: {_isExpense},
                onSelectionChanged: (s) {
                  setState(() {
                    _isExpense = s.first;
                    // Categories differ per type, so pick the first valid one.
                    _categoryId = (_isExpense ? Categories.expense : Categories.income).first.id;
                  });
                },
              ),
            ),
            const SizedBox(height: 24),

            // ---------- Amount ----------
            TextFormField(
              controller: _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: accent),
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixText: '₱ ',
                filled: true,
                fillColor: scheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
              ),
              validator: _validateAmount,
            ),
            const SizedBox(height: 24),

            // ---------- Category ----------
            const Text('Category',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.map((c) {
                return ChoiceChip(
                  avatar: Icon(c.icon, size: 18, color: c.color),
                  label: Text(c.name),
                  selected: _categoryId == c.id,
                  selectedColor: c.color.withValues(alpha: 0.25),
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _categoryId = c.id);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // ---------- Wallet ----------
            const Text('Wallet',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: fin.wallets.map((w) {
                return ChoiceChip(
                  avatar: Icon(Icons.account_balance_wallet_rounded,
                      size: 18, color: Color(w.colorValue)),
                  label: Text('${w.name} • ${peso(fin.balanceOf(w.id, excludeTxnId: _editing?.id), decimals: false)}'),
                  selected: _walletId == w.id,
                  onSelected: (_) => setState(() => _walletId = w.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // ---------- Date ----------
            Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: ListTile(
                leading: const Icon(Icons.calendar_today_rounded),
                title: Text(shortDate(_date)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _pickDate,
              ),
            ),
            const SizedBox(height: 16),

            // ---------- Note ----------
            TextFormField(
              controller: _noteCtrl,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Note (optional)',
                prefixIcon: const Icon(Icons.edit_note_rounded),
                filled: true,
                fillColor: scheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              height: 56,
              child: FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check_rounded),
                label: Text(
                  _editing == null ? 'Save transaction' : 'Save changes',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
