// A place where money is kept: Cash, GCash, a bank account, ...
// The CURRENT balance is not stored here. It is calculated from the
// starting balance plus all transactions, so edits and deletes stay correct.
class Wallet {
  final String id;
  final String name;
  final double startingBalance;
  final int colorValue;

  Wallet({
    required this.id,
    required this.name,
    required this.startingBalance,
    required this.colorValue,
  });

  // Converting to/from JSON lets us save the wallet on the device.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'startingBalance': startingBalance,
        'colorValue': colorValue,
      };

  factory Wallet.fromJson(Map<String, dynamic> json) => Wallet(
        id: json['id'] as String,
        name: json['name'] as String,
        startingBalance: (json['startingBalance'] as num).toDouble(),
        colorValue: json['colorValue'] as int,
      );
}
