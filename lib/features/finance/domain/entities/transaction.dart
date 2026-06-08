enum TransactionType { salary, bonus, penalty, advance }

class FinanceTransaction {
  final int id;
  final int userId;
  final TransactionType type;
  final double amount;
  final String reason;
  final DateTime date;
  final bool isPaid;

  FinanceTransaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.reason,
    required this.date,
    required this.isPaid,
  });
}
