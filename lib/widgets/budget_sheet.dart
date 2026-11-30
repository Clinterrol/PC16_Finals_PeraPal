import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/finance_provider.dart';

// Bottom sheet for creating or editing a monthly budget.
class BudgetSheet extends StatefulWidget {
  final String? categoryId; // when set, we are editing that budget

  const BudgetSheet({super.key, this.categoryId});

  static Future<void> show(BuildContext context, {String? categoryId}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BudgetSheet(categoryId: categoryId),
    );
  }

  @override
  State<BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<BudgetSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  late String _categoryId;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.categoryId ?? Categories.expense.first.id;
    final existing = context.read<FinanceProvider>().budgets[_categoryId];
    if (existing != null) _amountCtrl.text = existing.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.parse(_amountCtrl.text.replaceAll(',', '').trim());
    context.read<FinanceProvider>().setBudget(_categoryId, amount);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Lifts the sheet above the keyboard.
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.categoryId == null ? 'Set a monthly budget' : 'Edit budget',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: Categories.expense.map((c) {
                return ChoiceChip(
                  avatar: Icon(c.icon, size: 18, color: c.color),
                  label: Text(c.name),
                  selected: _categoryId == c.id,
                  // The category can't be changed while editing an existing budget.
                  onSelected: widget.categoryId != null
                      ? null
                      : (_) {
                          setState(() => _categoryId = c.id);
                          final existing =
                              context.read<FinanceProvider>().budgets[c.id];
                          _amountCtrl.text =
                              existing == null ? '' : existing.toStringAsFixed(0);
                        },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Monthly limit',
                prefixText: '₱ ',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
              validator: (v) {
                final text = (v ?? '').replaceAll(',', '').trim();
                if (text.isEmpty) return 'Enter a limit';
                final n = double.tryParse(text);
                if (n == null) return 'Numbers only, please';
                if (n <= 0) return 'Limit must be more than ₱0';
                if (n > 1000000) return 'Max is ₱1,000,000';
                return null;
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(onPressed: _save, child: const Text('Save budget')),
            ),
          ],
        ),
      ),
    );
  }
}
