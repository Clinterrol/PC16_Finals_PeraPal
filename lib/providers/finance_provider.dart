import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/txn.dart';
import '../models/wallet.dart';
import '../theme/app_colors.dart';

// The single source of truth for the whole app: wallets, transactions,
// budgets and settings. Every screen reads from here, and every change
// is saved to the device so nothing is lost when the app closes.
class FinanceProvider extends ChangeNotifier {
  static const _storageKey = 'perapal_data_v1';

  final List<Wallet> _wallets = [];
  final List<Txn> _txns = [];
  final Map<String, double> _budgets = {}; // categoryId -> monthly limit
  bool isDarkMode = false;
  String userName = ''; // set on the welcome screen

  // ---------- Read-only views of the data ----------
  List<Wallet> get wallets => List.unmodifiable(_wallets);
  Map<String, double> get budgets => Map.unmodifiable(_budgets);

  // Newest first.
  List<Txn> get transactions {
    final list = [..._txns];
    list.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
    return list;
  }

  Wallet? walletById(String id) {
    for (final w in _wallets) {
      if (w.id == id) return w;
    }
    return null;
  }

  // ---------- Balances ----------
  // Balance = starting balance + income - expenses.
  // excludeTxnId lets the edit screen ignore the transaction being edited.
  double balanceOf(String walletId, {String? excludeTxnId}) {
    final wallet = walletById(walletId);
    if (wallet == null) return 0;
    double total = wallet.startingBalance;
    for (final t in _txns) {
      if (t.walletId != walletId || t.id == excludeTxnId) continue;
      total += t.isExpense ? -t.amount : t.amount;
    }
    return total;
  }

  double get totalBalance =>
      _wallets.fold(0.0, (sum, w) => sum + balanceOf(w.id));

  // ---------- This month's numbers ----------
  bool _isThisMonth(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month;
  }

  double get monthIncome => _txns
      .where((t) => !t.isExpense && _isThisMonth(t.date))
      .fold(0.0, (sum, t) => sum + t.amount);

  double get monthExpense => _txns
      .where((t) => t.isExpense && _isThisMonth(t.date))
      .fold(0.0, (sum, t) => sum + t.amount);

  // categoryId -> total spent this month.
  Map<String, double> spendingByCategory() {
    final map = <String, double>{};
    for (final t in _txns) {
      if (!t.isExpense || !_isThisMonth(t.date)) continue;
      map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount;
    }
    return map;
  }

  double spentThisMonth(String categoryId) =>
      spendingByCategory()[categoryId] ?? 0;

  // Spending for each of the last 7 days (oldest first), for the weekly bars.
  List<MapEntry<DateTime, double>> last7DaysSpending() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final result = <MapEntry<DateTime, double>>[];
    for (int i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final total = _txns
          .where((t) =>
              t.isExpense &&
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .fold(0.0, (sum, t) => sum + t.amount);
      result.add(MapEntry(day, total));
    }
    return result;
  }

  // ---------- Transactions ----------
  void addTxn(Txn txn) {
    _txns.add(txn);
    _commit();
  }

  void updateTxn(Txn updated) {
    final index = _txns.indexWhere((t) => t.id == updated.id);
    if (index == -1) return;
    _txns[index] = updated;
    _commit();
  }

  void deleteTxn(String id) {
    _txns.removeWhere((t) => t.id == id);
    _commit();
  }

  // ---------- Wallets ----------
  void addWallet(String name, double startingBalance) {
    _wallets.add(Wallet(
      id: 'w_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      startingBalance: startingBalance,
      colorValue: AppColors
          .walletPalette[_wallets.length % AppColors.walletPalette.length]
          .toARGB32(),
    ));
    _commit();
  }

  // Returns an error message, or null when the wallet was deleted.
  String? deleteWallet(String id) {
    if (_wallets.length <= 1) return 'You need at least one wallet.';
    if (_txns.any((t) => t.walletId == id)) {
      return 'This wallet still has transactions. Delete them first.';
    }
    _wallets.removeWhere((w) => w.id == id);
    _commit();
    return null;
  }

  bool walletNameTaken(String name) => _wallets
      .any((w) => w.name.toLowerCase() == name.trim().toLowerCase());

  // ---------- Budgets ----------
  void setBudget(String categoryId, double limit) {
    _budgets[categoryId] = limit;
    _commit();
  }

  void removeBudget(String categoryId) {
    _budgets.remove(categoryId);
    _commit();
  }

  // ---------- Profile ----------
  // True once the user has entered their name on the welcome screen.
  bool get hasProfile => userName.trim().isNotEmpty;

  void setUserName(String name) {
    userName = name.trim();
    _commit();
  }

  // ---------- Settings ----------
  void toggleTheme(bool value) {
    isDarkMode = value;
    _commit();
  }

  // ---------- Demo data and reset ----------
  void resetAll() {
    _wallets.clear();
    _txns.clear();
    _budgets.clear();
    userName = '';
    _seedDefaults();
    _commit();
  }

  // Fills the app with example data so the demo video looks full.
  void loadSampleData() {
    _wallets.clear();
    _txns.clear();
    _budgets.clear();
    _wallets.addAll([
      Wallet(id: 'w_cash', name: 'Cash', startingBalance: 0, colorValue: AppColors.walletPalette[0].toARGB32()),
      Wallet(id: 'w_gcash', name: 'GCash', startingBalance: 0, colorValue: AppColors.walletPalette[1].toARGB32()),
      Wallet(id: 'w_bank', name: 'Bank', startingBalance: 2500, colorValue: AppColors.walletPalette[2].toARGB32()),
    ]);

    final now = DateTime.now();
    // Keeps sample dates inside the current month so stats are never empty.
    DateTime daysAgo(int n) {
      final d = now.subtract(Duration(days: n));
      return d.month == now.month ? d : DateTime(now.year, now.month, 1);
    }

    // amount, isExpense, category, wallet, daysAgo, note
    final rows = <(double, bool, String, String, int, String)>[
      (5000, false, 'allowance', 'w_gcash', 6, 'Weekly allowance'),
      (1500, false, 'gift', 'w_cash', 5, 'Regalo from Tita'),
      (120, true, 'food', 'w_cash', 0, 'Lunch'),
      (85, true, 'food', 'w_cash', 1, 'Ulam and rice'),
      (60, true, 'transport', 'w_cash', 1, 'Jeep and tricycle'),
      (299, true, 'load', 'w_gcash', 2, 'Data promo'),
      (450, true, 'school', 'w_gcash', 2, 'Printing and bond paper'),
      (180, true, 'food', 'w_gcash', 3, 'Milk tea and snacks'),
      (650, true, 'shopping', 'w_gcash', 4, 'New shirt'),
      (350, true, 'fun', 'w_gcash', 4, 'Movie with friends'),
      (95, true, 'transport', 'w_cash', 5, 'Commute'),
      (1200, true, 'bills', 'w_gcash', 5, 'Internet share'),
      (140, true, 'food', 'w_cash', 6, 'Dinner'),
    ];
    for (var i = 0; i < rows.length; i++) {
      final r = rows[i];
      _txns.add(Txn(
        id: 'sample_$i',
        amount: r.$1,
        isExpense: r.$2,
        categoryId: r.$3,
        walletId: r.$4,
        date: daysAgo(r.$5),
        note: r.$6,
      ));
    }

    _budgets.addAll({'food': 1500, 'transport': 500, 'load': 300, 'fun': 400});
    _commit();
  }

  // ---------- Saving and loading ----------
  void _seedDefaults() {
    _wallets.addAll([
      Wallet(id: 'w_cash', name: 'Cash', startingBalance: 0, colorValue: AppColors.walletPalette[0].toARGB32()),
      Wallet(id: 'w_gcash', name: 'GCash', startingBalance: 0, colorValue: AppColors.walletPalette[1].toARGB32()),
    ]);
  }

  // Called once from main() before the app starts.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null) {
        _seedDefaults(); // first launch
        return;
      }
      final data = jsonDecode(raw) as Map<String, dynamic>;
      _wallets.addAll((data['wallets'] as List)
          .map((e) => Wallet.fromJson(e as Map<String, dynamic>)));
      _txns.addAll((data['txns'] as List)
          .map((e) => Txn.fromJson(e as Map<String, dynamic>)));
      (data['budgets'] as Map<String, dynamic>).forEach((key, value) {
        _budgets[key] = (value as num).toDouble();
      });
      isDarkMode = (data['dark'] as bool?) ?? false;
      userName = (data['userName'] as String?) ?? '';
    } catch (_) {
      // If the saved data is damaged, start fresh instead of crashing.
      _wallets.clear();
      _txns.clear();
      _budgets.clear();
      _seedDefaults();
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {
        'wallets': _wallets.map((w) => w.toJson()).toList(),
        'txns': _txns.map((t) => t.toJson()).toList(),
        'budgets': _budgets,
        'dark': isDarkMode,
        'userName': userName,
      };
      await prefs.setString(_storageKey, jsonEncode(data));
    } catch (_) {
      // Saving is best-effort; the app keeps working even if it fails.
    }
  }

  // Every change goes through here: refresh the screens, then save.
  void _commit() {
    notifyListeners();
    _save();
  }
}