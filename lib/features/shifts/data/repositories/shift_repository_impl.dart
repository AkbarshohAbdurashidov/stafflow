import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/token_service.dart';
import '../../domain/entities/shift.dart';
import '../../domain/entities/shift_assignment.dart';
import '../../domain/repositories/shift_repository.dart';

class ShiftRepositoryImpl implements ShiftRepository {
  final http.Client client;
  final TokenService tokenService;
  final String baseUrl = ApiConstants.baseUrl;

  ShiftRepositoryImpl({required this.client, required this.tokenService});

  Future<Map<String, String>> _getHeaders() async {
    final token = await tokenService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<List<Shift>> getShifts() async {
    developer.log('getShifts', name: 'SHIFT');
    final response = await client.get(
      Uri.parse('$baseUrl/shifts/'),
      headers: await _getHeaders(),
    );
    developer.log('getShifts status: ${response.statusCode}', name: 'SHIFT');
    developer.log('getShifts body: ${response.body}', name: 'SHIFT');
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map(_mapToShift).toList();
    }
    if (response.statusCode == 403) {
      throw Exception('Ruxsat yo\'q: smena ma\'lumotlarini ko\'rish uchun HR yoki Admin huquqi kerak');
    }
    throw Exception(_extractError(response,
        'Smenalarni yuklashda xatolik (${response.statusCode})'));
  }

  @override
  Future<Shift> createShift({
    required String name,
    required String startTime,
    required String endTime,
    String? description,
  }) async {
    developer.log('createShift: $name', name: 'SHIFT');
    final response = await client.post(
      Uri.parse('$baseUrl/shifts/'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'name': name,
        'start_time': startTime,
        'end_time': endTime,
        if (description != null && description.isNotEmpty) 'description': description,
      }),
    );
    developer.log('createShift status: ${response.statusCode}', name: 'SHIFT');
    developer.log('createShift body: ${response.body}', name: 'SHIFT');
    if (response.statusCode == 200 || response.statusCode == 201) {
      return _mapToShift(jsonDecode(response.body));
    }
    throw Exception(_extractError(response, 'Smena yaratishda xatolik'));
  }

  @override
  Future<Shift> updateShift({
    required int shiftId,
    required String name,
    required String startTime,
    required String endTime,
    String? description,
  }) async {
    developer.log('updateShift: $shiftId', name: 'SHIFT');
    final response = await client.patch(
      Uri.parse('$baseUrl/shifts/$shiftId'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'name': name,
        'start_time': startTime,
        'end_time': endTime,
        if (description != null) 'description': description,
      }),
    );
    developer.log('updateShift status: ${response.statusCode}', name: 'SHIFT');
    if (response.statusCode == 200) {
      return _mapToShift(jsonDecode(response.body));
    }
    final msg = _extractError(response, 'Smenani tahrirlashda xatolik');
    throw Exception(msg);
  }

  @override
  Future<ShiftAssignment> assignShift({
    required int userId,
    required int shiftId,
    required String date,
  }) async {
    final body = {'user_id': userId, 'shift_id': shiftId, 'date': date};
    developer.log('assignShift request: $body', name: 'SHIFT');
    final response = await client.post(
      Uri.parse('$baseUrl/shifts/assign'),
      headers: await _getHeaders(),
      body: jsonEncode(body),
    );
    developer.log('assignShift status: ${response.statusCode}', name: 'SHIFT');
    developer.log('assignShift body: ${response.body}', name: 'SHIFT');
    if (response.statusCode == 200 || response.statusCode == 201) {
      return _mapToAssignment(jsonDecode(response.body));
    }
    throw Exception(_extractError(response, 'Smenani biriktirishda xatolik (${response.statusCode})'));
  }

  @override
  Future<List<ShiftAssignment>> getAssignments({String? targetDate}) async {
    developer.log('getAssignments: date=$targetDate', name: 'SHIFT');
    final uri = Uri.parse('$baseUrl/shifts/assignments').replace(
      queryParameters: targetDate != null ? {'target_date': targetDate} : null,
    );
    final response = await client.get(uri, headers: await _getHeaders());
    developer.log('getAssignments status: ${response.statusCode}', name: 'SHIFT');
    developer.log('getAssignments body: ${response.body}', name: 'SHIFT');
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map(_mapToAssignment).toList();
    }
    // 500 — server-side bug when no assignments exist for date, treat as empty
    if (response.statusCode == 500) {
      developer.log('getAssignments 500 — returning empty list', name: 'SHIFT');
      return [];
    }
    throw Exception(_extractError(response,
        'Biriktirishlarni yuklashda xatolik (${response.statusCode})'));
  }

  @override
  Future<List<ShiftAssignment>> getEmployeeHistory(int userId) async {
    developer.log('getEmployeeHistory: userId=$userId', name: 'SHIFT');
    final response = await client.get(
      Uri.parse('$baseUrl/shifts/history/$userId'),
      headers: await _getHeaders(),
    );
    developer.log('getEmployeeHistory status: ${response.statusCode}', name: 'SHIFT');
    developer.log('getEmployeeHistory body: ${response.body}', name: 'SHIFT');
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map(_mapToAssignment).toList();
    }
    throw Exception(_extractError(response,
        'Smena tarixini yuklashda xatolik (${response.statusCode})'));
  }

  Shift _mapToShift(dynamic json) {
    return Shift(
      id: (json['id'] as num).toInt(),
      name: json['name'] ?? '',
      startTime: _trimTime(json['start_time'] ?? ''),
      endTime: _trimTime(json['end_time'] ?? ''),
      description: json['description'],
    );
  }

  ShiftAssignment _mapToAssignment(dynamic json) {
    return ShiftAssignment(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      shiftId: (json['shift_id'] as num).toInt(),
      date: DateTime.parse(json['date']),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      shift: _mapToShift(json['shift']),
    );
  }

  // API returns "HH:MM:SS.mmmZ" — keep only "HH:MM"
  String _trimTime(String t) {
    if (t.length >= 5) return t.substring(0, 5);
    return t;
  }

  String _extractError(http.Response response, String fallback) {
    try {
      final data = jsonDecode(response.body);
      if (data is Map) {
        final detail = data['detail'];
        if (detail is String && detail.isNotEmpty) return detail;
        if (detail is List && detail.isNotEmpty) {
          final msg = detail
              .whereType<Map>()
              .map((e) => e['msg']?.toString() ?? '')
              .where((s) => s.isNotEmpty)
              .join(', ');
          if (msg.isNotEmpty) return msg;
        }
        final message = data['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    } catch (_) {}
    return fallback;
  }
}
