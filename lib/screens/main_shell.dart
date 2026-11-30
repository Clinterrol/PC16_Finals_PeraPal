import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'history_screen.dart';
import 'budgets_screen.dart';
import 'stats_screen.dart';

// The frame around the four main tabs: bottom navigation + the "Add" button.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(onSeeAll: () => setState(() => _index = 1)),
      const HistoryTab(),
      const BudgetsTab(),
      const StatsTab(),
    ];

    return Scaffold(
      // IndexedStack keeps each tab alive, so search text and scroll are not lost.
      body: SafeArea(child: IndexedStack(index: _index, children: pages)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/add'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.receipt_long_rounded), label: 'History'),
          NavigationDestination(icon: Icon(Icons.savings_rounded), label: 'Budgets'),
          NavigationDestination(icon: Icon(Icons.pie_chart_rounded), label: 'Stats'),
        ],
      ),
    );
  }
}
