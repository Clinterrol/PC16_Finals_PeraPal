import 'package:flutter/material.dart';

// A spending or income category (Food, Pamasahe, Allowance, ...).
// Categories are fixed app data, so they are const and never saved.
class Category {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isExpense;
  const Category(this.id, this.name, this.icon, this.color, this.isExpense);
}

class Categories {
  static const all = <Category>[
    Category('food', 'Food & Ulam', Icons.restaurant_rounded, Color(0xFFFF8A65), true),
    Category('transport', 'Pamasahe', Icons.directions_bus_rounded, Color(0xFF42A5F5), true),
    Category('load', 'Load & Data', Icons.phone_android_rounded, Color(0xFF7E57C2), true),
    Category('school', 'School', Icons.school_rounded, Color(0xFFFFB300), true),
    Category('bills', 'Bills', Icons.receipt_long_rounded, Color(0xFF26A69A), true),
    Category('shopping', 'Shopping', Icons.shopping_bag_rounded, Color(0xFFEC407A), true),
    Category('health', 'Health', Icons.favorite_rounded, Color(0xFFEF5350), true),
    Category('fun', 'Gala & Fun', Icons.movie_rounded, Color(0xFF5C6BC0), true),
    Category('other_exp', 'Other', Icons.more_horiz_rounded, Color(0xFF8D9AA5), true),
    Category('allowance', 'Allowance', Icons.account_balance_wallet_rounded, Color(0xFF2EC27E), false),
    Category('salary', 'Salary', Icons.work_rounded, Color(0xFF00A884), false),
    Category('gift', 'Regalo', Icons.card_giftcard_rounded, Color(0xFFFFA726), false),
    Category('other_inc', 'Other income', Icons.add_circle_rounded, Color(0xFF8D9AA5), false),
  ];

  static final List<Category> expense = all.where((c) => c.isExpense).toList();
  static final List<Category> income = all.where((c) => !c.isExpense).toList();

  // Looks a category up by id; falls back to "Other" if the id is unknown.
  static Category byId(String id) =>
      all.firstWhere((c) => c.id == id, orElse: () => all[8]);
}
