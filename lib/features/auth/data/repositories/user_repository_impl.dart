import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/token_service.dart';
import '../../domain/entities/employee.dart';
import '../../domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final http.Client client;
  final TokenService tokenService;
  final String baseUrl = ApiConstants.baseUrl;

  UserRepositoryImpl({required this.client, required this.tokenService});

  Future<Map<String, String>> _getHeaders() async {
    final token = await tokenService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<List<Employee>> getAllUsers() async {
    final response = await client.get(
      Uri.parse('$baseUrl/users/'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((item) => _mapToEmployee(item)).toList();
    } else {
      throw Exception('Xodimlarni yuklashda xatolik');
    }
  }

  @override
  Future<Employee> createUser(Employee employee, String password) async {
    final nameParts = employee.name.trim().split(RegExp(r'\s+'));
    final firstName = nameParts.first;
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    final body = <String, dynamic>{
      'first_name': firstName,
      'last_name': lastName,
      'password': password,
      'role': _roleToString(employee.role),
      'position': employee.position,
      'base_salary': employee.baseSalary,
      'expected_monthly_hours': employee.expectedMonthlyHours ?? 160,
      'is_active': true,
      'work_start_time': _shiftStartTime(employee.shiftType),
      'work_end_time': _shiftEndTime(employee.shiftType),
    };
    if (employee.email != null && employee.email!.isNotEmpty) {
      body['email'] = employee.email;
    }
    if (employee.phone != null && employee.phone!.isNotEmpty) {
      body['phone'] = employee.phone;
    }

    final response = await client.post(
      Uri.parse('$baseUrl/users/'),
      headers: await _getHeaders(),
      body: jsonEncode(body),
    );

    developer.log('createUser body: ${jsonEncode(body)}', name: 'USER_REPO');
    developer.log('createUser status: ${response.statusCode}', name: 'USER_REPO');
    developer.log('createUser response: ${response.body}', name: 'USER_REPO');

    if (response.statusCode == 200 || response.statusCode == 201) {
      return _mapToEmployee(jsonDecode(response.body));
    } else {
      final msg = _parseError(response.body);
      throw Exception(msg);
    }
  }

  @override
  Future<Employee> updateEmployee(String employeeId, Map<String, dynamic> data) async {
    final response = await client.patch(
      Uri.parse('$baseUrl/users/$employeeId'),
      headers: await _getHeaders(),
      body: jsonEncode(data),
    );
    if (response.statusCode == 200) {
      return _mapToEmployee(jsonDecode(response.body));
    } else {
      throw Exception('Xodimni yangilashda xatolik');
    }
  }

  @override
  Future<Employee> updateProfile(Map<String, dynamic> data) async {
    final response = await client.put(
      Uri.parse('$baseUrl/users/me'),
      headers: await _getHeaders(),
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return _mapToEmployee(jsonDecode(response.body));
    } else {
      throw Exception('Profilni yangilashda xatolik');
    }
  }

  @override
  Future<void> changePassword(String oldPassword, String newPassword) async {
    final response = await client.post(
      Uri.parse('$baseUrl/users/me/change-password'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'old_password': oldPassword,
        'new_password': newPassword,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Parolni o\'zgartirishda xatolik');
    }
  }

  @override
  Future<String> uploadAvatar(File imageFile) async {
    final token = await tokenService.getToken();
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/users/me/avatar'));
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['avatar_url'] ?? '';
    } else {
      throw Exception('Avatar yuklashda xatolik');
    }
  }

  Employee _mapToEmployee(Map<String, dynamic> json) {
    final firstName = json['first_name'] ?? '';
    final lastName = json['last_name'] ?? '';
    final fullName = [firstName, lastName].where((s) => s.isNotEmpty).join(' ');

    final rolesRaw = json['roles'];
    final rbacRoles = rolesRaw is List
        ? rolesRaw.map((r) {
            if (r is String) return r;
            if (r is Map) return (r['name'] ?? '').toString();
            return r.toString();
          }).where((s) => s.isNotEmpty).toList()
        : <String>[];

    return Employee(
      id: (json['id'] ?? '').toString(),
      name: fullName.isNotEmpty ? fullName : (json['full_name'] ?? json['name'] ?? ''),
      email: json['email'],
      phone: json['phone'],
      position: json['position'] ?? '',
      shiftType: _timesToShiftType(json['work_start_time'], json['work_end_time']),
      role: _stringToRole(json['role']),
      baseSalary: (json['base_salary'] ?? 0).toDouble(),
      expectedMonthlyHours: (json['expected_monthly_hours'] as num?)?.toInt(),
      profileImageUrl: json['avatar_url'],
      rbacRoles: rbacRoles,
    );
  }

  ShiftType _timesToShiftType(String? start, String? end) {
    if (end == null) return ShiftType.fullTime;
    final endHour = int.tryParse(end.split(':').first) ?? 18;
    if (endHour <= 14) return ShiftType.partTime;
    return ShiftType.fullTime;
  }

  String _shiftStartTime(ShiftType shift) => '09:00:00';

  String _shiftEndTime(ShiftType shift) {
    switch (shift) {
      case ShiftType.partTime: return '14:00:00';
      case ShiftType.fullTime:
      case ShiftType.remote: return '18:00:00';
    }
  }

  String _parseError(String body, {String fallback = 'Xatolik yuz berdi'}) {
    developer.log('parseError raw: $body', name: 'USER_REPO');
    try {
      final json = jsonDecode(body);
      if (json is Map) {
        // FastAPI: {"detail": "some string"}
        final detail = json['detail'];
        if (detail is String && detail.isNotEmpty) return detail;
        // FastAPI 422: {"detail": [{"loc":[...],"msg":"...","type":"..."}]}
        if (detail is List && detail.isNotEmpty) {
          final msgs = detail
              .whereType<Map>()
              .map((e) => e['msg']?.toString() ?? '')
              .where((s) => s.isNotEmpty)
              .toList();
          if (msgs.isNotEmpty) return msgs.join(', ');
        }
        // {"message": "..."}
        final message = json['message'];
        if (message is String && message.isNotEmpty) return message;
        // {"email": ["already registered"]} style
        for (final val in json.values) {
          if (val is List && val.isNotEmpty) return val.first.toString();
          if (val is String && val.isNotEmpty) return val;
        }
      }
    } catch (_) {}
    return fallback;
  }

  UserRole _stringToRole(String? role) {
    switch (role?.toLowerCase()) {
      case 'admin': return UserRole.admin;
      case 'hr_manager':
      case 'hr': return UserRole.hrManager;
      default: return UserRole.employee;
    }
  }

  String _roleToString(UserRole role) {
    switch (role) {
      case UserRole.admin: return 'admin';
      case UserRole.hrManager: return 'hr_manager';
      case UserRole.employee: return 'employee';
    }
  }
}
