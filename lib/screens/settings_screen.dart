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
