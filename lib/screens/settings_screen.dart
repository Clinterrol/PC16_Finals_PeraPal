import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../widgets/app_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Shows a yes/no dialog, and runs onYes if the user confirms.
  void _confirm(BuildContext context,
      {required String title,
      required String message,
      required VoidCallback onYes}) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              onYes();
            },
            child: const Text('Yes'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fin = context.watch<FinanceProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ListTile(
              leading: const Icon(Icons.person_rounded),
              title: const Text('Your name'),
              subtitle: Text(fin.userName),
              trailing: const Icon(Icons.edit_rounded),
              onTap: () => showDialog(
                context: context,
                builder: (_) => _EditNameDialog(current: fin.userName),
              ),
            ),
          ),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SwitchListTile(
              secondary: Icon(fin.isDarkMode
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded),
              title: const Text('Dark mode'),
              value: fin.isDarkMode,
              onChanged: fin.toggleTheme,
            ),
          ),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ListTile(
              leading: const Icon(Icons.auto_awesome_rounded),
              title: const Text('Load sample data'),
              subtitle: const Text('Fills the app with example wallets and transactions'),
              onTap: () => _confirm(
                context,
                title: 'Load sample data?',
                message: 'This replaces your current wallets, transactions and budgets.',
                onYes: () {
                  fin.loadSampleData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      behavior: SnackBarBehavior.floating,
                      content: Text('Sample data loaded'),
                    ),
                  );
                },
              ),
            ),
          ),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ListTile(
              leading: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent),
              title: const Text('Reset all data'),
              subtitle: const Text('Deletes everything and starts fresh'),
              onTap: () => _confirm(
                context,
                title: 'Reset all data?',
                message: 'All wallets, transactions and budgets will be deleted. This cannot be undone.',
                onYes: () {
                  fin.resetAll();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      behavior: SnackBarBehavior.floating,
                      content: Text('All data cleared'),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'PeraPal v1.0\nYour data is saved on this device only.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Small dialog for changing the saved name.
class _EditNameDialog extends StatefulWidget {
  final String current;
  const _EditNameDialog({required this.current});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ctrl =
      TextEditingController(text: widget.current);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<FinanceProvider>().setUserName(_ctrl.text);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change your name'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _ctrl,
          textCapitalization: TextCapitalization.words,
          maxLength: 20,
          decoration: const InputDecoration(labelText: 'Your name'),
          validator: (v) {
            final text = (v ?? '').trim();
            if (text.isEmpty) return 'Please enter your name';
            if (text.length < 2) return 'Use at least 2 characters';
            if (!RegExp(r"^[\p{L} .'-]+$", unicode: true).hasMatch(text)) {
              return 'Letters only, please';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}