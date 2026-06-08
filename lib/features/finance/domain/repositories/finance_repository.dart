import '../entities/transaction.dart';
import '../entities/salary.dart';

abstract class FinanceRepository {
  Future<List<FinanceTransaction>> getMyTransactions();
  Future<Salary> getMySalary(int month, int year);
  Future<Salary> calculateMySalary(int month, int year);
  Future<void> createTransaction({
    required int userId,
    required String type,
    required double amount,
    required String reason,
  });
  
  Future<List<Salary>> getAllSalaries(int month, int year);
  Future<List<FinanceTransaction>> getTransactions(int? userId);
  Future<List<Salary>> getMySalaryHistory();
  Future<Salary?> getMyLatestSalary();
  Future<Map<String, dynamic>> getMyYearlySummary(int year);
}
