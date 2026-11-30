// One money movement: either an expense or an income.
class Txn {
  final String id;
  final double amount; // always positive; isExpense decides the direction
  final bool isExpense;
  final String categoryId;
  final String walletId;
  final DateTime date;
  final String note;

  Txn({
    required this.id,
    required this.amount,
    required this.isExpense,
    required this.categoryId,
    required this.walletId,
    required this.date,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'isExpense': isExpense,
        'categoryId': categoryId,
        'walletId': walletId,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory Txn.fromJson(Map<String, dynamic> json) => Txn(
        id: json['id'] as String,
        amount: (json['amount'] as num).toDouble(),
        isExpense: json['isExpense'] as bool,
        categoryId: json['categoryId'] as String,
        walletId: json['walletId'] as String,
        date: DateTime.parse(json['date'] as String),
        note: (json['note'] as String?) ?? '',
      );
}
