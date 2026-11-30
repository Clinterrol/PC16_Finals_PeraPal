import 'package:flutter/material.dart';
import '../models/wallet.dart';
import '../utils/formatters.dart';

// A small coloured card for one wallet (name + current balance).
class WalletCard extends StatelessWidget {
  final Wallet wallet;
  final double balance;

  const WalletCard({super.key, required this.wallet, required this.balance});

  @override
  Widget build(BuildContext context) {
    final color = Color(wallet.colorValue);
    return Container(
      width: 150,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet_rounded, color: color, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  wallet.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          Text(
            peso(balance, decimals: false),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
