class Salary {
  final int userId;
  final String fullName;
  final int month;
  final int year;
  final double baseSalary;
  final double totalWorkedHours;
  final double expectedHours;
  final double bonusTotal;
  final double penaltyTotal;
  final double advanceTotal;
  final double netSalary;
  final String status;
  final DateTime calculatedAt;

  Salary({
    required this.userId,
    required this.fullName,
    required this.month,
    required this.year,
    required this.baseSalary,
    required this.totalWorkedHours,
    required this.expectedHours,
    required this.bonusTotal,
    required this.penaltyTotal,
    required this.advanceTotal,
    required this.netSalary,
    required this.status,
    required this.calculatedAt,
  });
}
