import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/token_service.dart';
import '../../domain/entities/salary.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/finance_repository.dart';

class FinanceRepositoryImpl implements FinanceRepository {
  final http.Client client;
  final TokenService tokenService;
  final String baseUrl = ApiConstants.baseUrl;

  FinanceRepositoryImpl({required this.client, required this.tokenService});

  Future<Map<String, String>> _getHeaders() async {
    final token = await tokenService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<Salary> getMySalary(int month, int year) async {
    developer.log('getMySalary: month=$month, year=$year', name: 'FINANCE');
    final response = await client.get(
      Uri.parse('$baseUrl/salary/my?month=$month&year=$year'),
      headers: await _getHeaders(),
    );

    developer.log('getMySalary status: ${response.statusCode}', name: 'FINANCE');

    if (response.statusCode == 200) {
      return _mapToSalary(jsonDecode(response.body));
    } else if (response.statusCode == 404) {
      developer.log('Salary not found, trying to calculate...', name: 'FINANCE');
      try {
        return await calculateMySalary(month, year);
      } catch (e) {
        developer.log('calculateMySalary failed: $e — returning empty salary', name: 'FINANCE');
        return Salary(
          userId: 0,
          fullName: '',
          month: month,
          year: year,
          baseSalary: 0,
          totalWorkedHours: 0,
          expectedHours: 0,
          bonusTotal: 0,
          penaltyTotal: 0,
          advanceTotal: 0,
          netSalary: 0,
          status: 'not_calculated',
          calculatedAt: DateTime.now(),
        );
      }
    } else {
      final data = jsonDecode(response.body);
      String errorMessage = 'Maosh ma\'lumotlarini yuklashda xatolik (${response.statusCode})';
      if (data['detail'] != null) {
        errorMessage = data['detail'] is List ? data['detail'][0]['msg'] : data['detail'].toString();
      }
      throw Exception(errorMessage);
    }
  }

  @override
  Future<Salary> calculateMySalary(int month, int year) async {
    developer.log('calculateMySalary: month=$month, year=$year', name: 'FINANCE');
    
    final userId = await tokenService.getUserId();
    if (userId == null) {
      throw Exception('Foydalanuvchi ID topilmadi. Qayta login qiling.');
    }

    // Backend expects /calculate/{user_id}
    final response = await client.post(
      Uri.parse('$baseUrl/salary/calculate/$userId'),
      headers: await _getHeaders(),
      body: jsonEncode({'month': month, 'year': year}),
    );

    developer.log('calculateMySalary status: ${response.statusCode}', name: 'FINANCE');
    developer.log('calculateMySalary body: ${response.body}', name: 'FINANCE');

    if (response.statusCode == 200 || response.statusCode == 201) {
      return _mapToSalary(jsonDecode(response.body));
    } else {
      try {
        final data = jsonDecode(response.body);
        String errorMessage = 'Maoshni hisoblashda xatolik (${response.statusCode})';
        if (data['detail'] != null) {
          errorMessage = data['detail'] is List ? data['detail'][0]['msg'] : data['detail'].toString();
        }
        throw Exception(errorMessage);
      } catch (e) {
        if (e is Exception && e.toString().contains('Maoshni hisoblashda xatolik')) rethrow;
        throw Exception('Serverda xatolik (${response.statusCode}): ${response.body}');
      }
    }
  }

  @override
  Future<List<FinanceTransaction>> getMyTransactions() async {
    final response = await client.get(
      Uri.parse('$baseUrl/salary/my/transactions'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((item) => _mapToTransaction(item)).toList();
    } else {
      throw Exception('Tranzaksiyalarni yuklashda xatolik');
    }
  }

  @override
  Future<void> createTransaction({
    required int userId,
    required String type,
    required double amount,
    required String reason,
  }) async {
    final response = await client.post(
      Uri.parse('$baseUrl/salary/transactions?user_id=$userId'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'type': type,
        'amount': amount,
        'reason': reason,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Tranzaksiya yaratishda xatolik');
    }
  }

  @override
  Future<List<Salary>> getAllSalaries(int month, int year) async {
    final response = await client.get(
      Uri.parse('$baseUrl/salary/all?month=$month&year=$year'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List salariesData = data['salaries'] ?? [];
      return salariesData.map((item) => _mapToSalary(item)).toList();
    } else {
      throw Exception('Barcha maoshlarni yuklashda xatolik (${response.statusCode})');
    }
  }

  @override
  Future<List<FinanceTransaction>> getTransactions(int? userId) async {
    final uri = userId != null 
        ? Uri.parse('$baseUrl/salary/transactions?user_id=$userId')
        : Uri.parse('$baseUrl/salary/transactions');
        
    final response = await client.get(
      uri,
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((item) => _mapToTransaction(item)).toList();
    } else {
      throw Exception('Tranzaksiyalarni yuklashda xatolik');
    }
  }

  @override
  Future<List<Salary>> getMySalaryHistory() async {
    final response = await client.get(
      Uri.parse('$baseUrl/salary/my/history'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List salariesData = data['salaries'] ?? [];
      return salariesData.map((item) => _mapToSalaryHistory(item)).toList();
    } else {
      throw Exception('Maosh tarixini yuklashda xatolik (${response.statusCode})');
    }
  }

  @override
  Future<Salary?> getMyLatestSalary() async {
    final response = await client.get(
      Uri.parse('$baseUrl/salary/my/latest'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List salariesData = data['salaries'] ?? [];
      if (salariesData.isNotEmpty) {
        return _mapToSalaryHistory(salariesData.first);
      }
      return null;
    } else if (response.statusCode == 404) {
      return null;
    } else {
      throw Exception('So\'nggi maoshni yuklashda xatolik (${response.statusCode})');
    }
  }

  @override
  Future<Map<String, dynamic>> getMyYearlySummary(int year) async {
    final response = await client.get(
      Uri.parse('$baseUrl/salary/my/yearly-summary?year=$year'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Yillik hisobotni yuklashda xatolik (${response.statusCode})');
    }
  }

  Salary _mapToSalaryHistory(Map<String, dynamic> json) {
    return Salary(
      userId: 0,
      fullName: '',
      month: (json['month'] as num?)?.toInt() ?? 0,
      year: (json['year'] as num?)?.toInt() ?? 0,
      baseSalary: 0,
      totalWorkedHours: 0,
      expectedHours: 0,
      bonusTotal: 0,
      penaltyTotal: 0,
      advanceTotal: 0,
      netSalary: (json['net_salary'] ?? 0).toDouble(),
      status: json['status'] ?? '',
      calculatedAt: json['calculated_at'] != null 
          ? DateTime.parse(json['calculated_at']) 
          : DateTime.now(),
    );
  }

  Salary _mapToSalary(Map<String, dynamic> json) {
    return Salary(
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      fullName: json['full_name'] ?? '',
      month: (json['month'] as num?)?.toInt() ?? 0,
      year: (json['year'] as num?)?.toInt() ?? 0,
      baseSalary: (json['base_salary'] ?? 0).toDouble(),
      totalWorkedHours: (json['total_worked_hours'] ?? 0).toDouble(),
      expectedHours: (json['expected_hours'] ?? 0).toDouble(),
      bonusTotal: (json['bonus_total'] ?? 0).toDouble(),
      penaltyTotal: (json['penalty_total'] ?? 0).toDouble(),
      advanceTotal: (json['advance_total'] ?? 0).toDouble(),
      netSalary: (json['net_salary'] ?? 0).toDouble(),
      status: json['status'] ?? '',
      calculatedAt: json['calculated_at'] != null 
          ? DateTime.parse(json['calculated_at']) 
          : DateTime.now(),
    );
  }

  FinanceTransaction _mapToTransaction(Map<String, dynamic> json) {
    return FinanceTransaction(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      type: _parseTransactionType(json['type']),
      amount: (json['amount'] ?? 0).toDouble(),
      reason: json['reason'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      isPaid: json['is_paid'] ?? false,
    );
  }

  TransactionType _parseTransactionType(String type) {
    switch (type) {
      case 'bonus': return TransactionType.bonus;
      case 'penalty': return TransactionType.penalty;
      case 'advance': return TransactionType.advance;
      default: return TransactionType.salary;
    }
  }
}
