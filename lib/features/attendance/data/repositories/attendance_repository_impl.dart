import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/token_service.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/repositories/attendance_repository.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final http.Client client;
  final TokenService tokenService;
  final String baseUrl = ApiConstants.baseUrl;

  AttendanceRepositoryImpl({required this.client, required this.tokenService});

  Future<Map<String, String>> _getHeaders() async {
    final token = await tokenService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<void> checkIn(DateTime time, {double? latitude, double? longitude}) async {
    final response = await client.post(
      Uri.parse('$baseUrl/attendance/check-in'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'latitude': latitude ?? 0,
        'longitude': longitude ?? 0,
      }),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      String errorMessage = 'Check-in failed';
      if (data['detail'] != null) {
        errorMessage = data['detail'] is List ? data['detail'][0]['msg'] : data['detail'].toString();
      }
      throw Exception(errorMessage);
    }
  }

  @override
  Future<void> checkOut(DateTime time, {double? latitude, double? longitude}) async {
    final response = await client.post(
      Uri.parse('$baseUrl/attendance/check-out'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'latitude': latitude ?? 0,
        'longitude': longitude ?? 0,
      }),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      String errorMessage = 'Check-out failed';
      if (data['detail'] != null) {
        errorMessage = data['detail'] is List ? data['detail'][0]['msg'] : data['detail'].toString();
      }
      throw Exception(errorMessage);
    }
  }

  @override
  Future<List<Attendance>> getAttendanceHistory() async {
    final response = await client.get(
      Uri.parse('$baseUrl/attendance/my-attendance'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final dynamic decodedBody = jsonDecode(response.body);
      if (decodedBody is List) {
        return decodedBody.map((item) => _mapToAttendance(item)).toList();
      }
      return [];
    } else {
      throw Exception('Failed to load history: ${response.statusCode}');
    }
  }

  @override
  Future<Attendance?> getTodayAttendance() async {
    final history = await getAttendanceHistory();
    if (history.isEmpty) return null;
    
    final now = DateTime.now();
    try {
      return history.firstWhere(
        (a) => a.checkIn != null && 
               a.checkIn!.day == now.day && 
               a.checkIn!.month == now.month && 
               a.checkIn!.year == now.year
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<Attendance>> getAllAttendance(DateTime date) async {
    final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    final response = await client.get(
      Uri.parse('$baseUrl/attendance/all?date=$dateStr'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final dynamic decodedBody = jsonDecode(response.body);
      if (decodedBody is List) {
        return decodedBody.map((item) => _mapToAttendance(item)).toList();
      }
      return [];
    } else {
      throw Exception('Failed to load all attendance: ${response.statusCode}');
    }
  }

  Attendance _mapToAttendance(Map<String, dynamic> json) {
    return Attendance(
      id: (json['id'] ?? 0).toString(),
      checkIn: json['check_in_time'] != null ? DateTime.parse(json['check_in_time']) : null,
      checkOut: json['check_out_time'] != null ? DateTime.parse(json['check_out_time']) : null,
      status: _parseStatus(json['status']),
      officeLocation: 'Main Office',
    );
  }

  AttendanceStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'ontime': return AttendanceStatus.onTime;
      case 'late': return AttendanceStatus.late;
      case 'absent': return AttendanceStatus.absent;
      case 'remote': return AttendanceStatus.remote;
      default: return AttendanceStatus.onTime;
    }
  }
}
