import 'package:flutter/material.dart';

// Every brand colour lives here, so changing the look of the app
// means editing one file.
class AppColors {
  static const primary = Color(0xFF0E9F8E);
  static const primaryDark = Color(0xFF0B6E8C);
  static const income = Color(0xFF2EC27E);
  static const expense = Color(0xFFFF6B6B);
  static const warning = Color(0xFFFFB300);

  // New wallets take their colour from this list in order.
  static const walletPalette = <Color>[
    Color(0xFF0E9F8E),
    Color(0xFF3B82F6),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
  ];
}
