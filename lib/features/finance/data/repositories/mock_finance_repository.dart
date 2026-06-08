import '../../domain/entities/transaction.dart';
import '../../domain/entities/salary.dart';
import '../../domain/repositories/finance_repository.dart';

class MockFinanceRepository implements FinanceRepository {
  @override
  Future<List<FinanceTransaction>> getMyTransactions() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      FinanceTransaction(
        id: 1,
        userId: 1,
        amount: 1200,
        type: TransactionType.salary,
        date: DateTime.now().subtract(const Duration(days: 5)),
        reason: 'Sentyabr oyi maoshi',
        isPaid: true,
      ),
      FinanceTransaction(
        id: 2,
        userId: 1,
        amount: 50,
        type: TransactionType.penalty,
        date: DateTime.now().subtract(const Duration(days: 3)),
        reason: 'Kech qolganlik uchun jarima',
        isPaid: true,
      ),
      FinanceTransaction(
        id: 3,
        userId: 1,
        amount: 200,
        type: TransactionType.bonus,
        date: DateTime.now().subtract(const Duration(days: 1)),
        reason: 'KPI natijalari uchun',
        isPaid: true,
      ),
    ];
  }

  @override
  Future<Salary> getMySalary(int month, int year) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Salary(
      userId: 1,
      fullName: "Shakhzod",
      month: month,
      year: year,
      baseSalary: 1000,
      totalWorkedHours: 160,
      expectedHours: 168,
      bonusTotal: 200,
      penaltyTotal: 50,
      advanceTotal: 0,
      netSalary: 1150,
      status: "Calculated",
      calculatedAt: DateTime.now(),
    );
  }

  @override
  Future<Salary> calculateMySalary(int month, int year) async {
    return getMySalary(month, year);
  }

  @override
  Future<void> createTransaction({
    required int userId,
    required String type,
    required double amount,
    required String reason,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Future<List<Salary>> getAllSalaries(int month, int year) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return [
      Salary(
        userId: 1,
        fullName: "Admin User",
        month: month,
        year: year,
        baseSalary: 0,
        totalWorkedHours: 160,
        expectedHours: 160,
        bonusTotal: 0,
        penaltyTotal: 0,
        advanceTotal: 0,
        netSalary: 0,
        status: "Active",
        calculatedAt: DateTime.now(),
      ),
      Salary(
        userId: 2,
        fullName: "HR Manager",
        month: month,
        year: year,
        baseSalary: 5000000,
        totalWorkedHours: 155,
        expectedHours: 160,
        bonusTotal: 500000,
        penaltyTotal: 100000,
        advanceTotal: 200000,
        netSalary: 5200000,
        status: "Calculated",
        calculatedAt: DateTime.now(),
      ),
      Salary(
        userId: 3,
        fullName: "Regular Employee",
        month: month,
        year: year,
        baseSalary: 3000000,
        totalWorkedHours: 140,
        expectedHours: 160,
        bonusTotal: 200000,
        penaltyTotal: 300000,
        advanceTotal: 500000,
        netSalary: 2400000,
        status: "Calculated",
        calculatedAt: DateTime.now(),
      ),
    ];
  }

  @override
  Future<List<FinanceTransaction>> getTransactions(int? userId) async {
    return getMyTransactions();
  }

  @override
  Future<List<Salary>> getMySalaryHistory() async {
    return [await getMySalary(DateTime.now().month, DateTime.now().year)];
  }

  @override
  Future<Salary?> getMyLatestSalary() async {
    return getMySalary(DateTime.now().month, DateTime.now().year);
  }

  @override
  Future<Map<String, dynamic>> getMyYearlySummary(int year) async {
    return {
      'total_earned': 12000000,
      'total_bonus': 1000000,
      'total_penalty': 200000,
      'average_monthly': 1000000,
    };
  }
}
