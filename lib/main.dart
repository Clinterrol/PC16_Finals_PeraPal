import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/finance_provider.dart';
import 'theme/app_theme.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/add_transaction_screen.dart';
import 'screens/wallets_screen.dart';
import 'screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load saved data BEFORE the first screen is drawn.
  final finance = FinanceProvider();
  await finance.load();

  runApp(
    // .value shares the already-loaded provider with every screen.
    ChangeNotifierProvider.value(
      value: finance,
      child: const PeraPalApp(),
    ),
  );
}

class PeraPalApp extends StatelessWidget {
  const PeraPalApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<FinanceProvider>().isDarkMode;
    return MaterialApp(
      title: 'PeraPal',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Brightness.light),
      darkTheme: AppTheme.build(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/',
      routes: {
        // New users see the welcome screen; returning users go straight to the app.
        '/': (context) => Consumer<FinanceProvider>(
              builder: (context, fin, child) =>
                  fin.hasProfile ? const MainShell() : const OnboardingScreen(),
            ),
        '/add': (_) => const AddTransactionScreen(), // optional Txn argument = edit mode
        '/wallets': (_) => const WalletsScreen(),
        '/settings': (_) => const SettingsScreen(),
      },
    );
  }
}