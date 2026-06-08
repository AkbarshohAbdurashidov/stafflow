import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/token_service.dart';
import '../../domain/entities/employee.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final http.Client client;
  final TokenService tokenService;
  final String baseUrl = ApiConstants.baseUrl;

  AuthRepositoryImpl({required this.client, required this.tokenService});

  @override
  Future<Employee> login(String identifier, String password) async {
    developer.log('Login boshlandi: $identifier', name: 'AUTH');
    try {
      final deviceId = await tokenService.getOrCreateDeviceId();
      final response = await client.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'accept': 'application/json',
        },
        body: jsonEncode({
          'identifier': identifier,
          'password': password,
          'device_id': deviceId,
        }),
      );

      developer.log('Login Status Code: ${response.statusCode}', name: 'AUTH');

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 202) {
        final data = jsonDecode(response.body);

        // Backend yangi qurilma aniqlasa temp_auth_token qaytaradi
        if (data['temp_auth_token'] != null) {
          developer.log('OTP talab qilinmoqda', name: 'AUTH');
          throw OtpRequiredException(data['temp_auth_token'].toString(),data['otp'].toString());
        }

        final token = data['access_token'];
        if (token != null) {
          await tokenService.saveToken(token);
          if (data['refresh_token'] != null) {
            await tokenService.saveRefreshToken(
                data['refresh_token'].toString());
          }
          developer.log('Token saqlandi, profil yuklanmoqda...', name: 'AUTH');
          final user = await _fetchUserProfile(token.toString());
          if (user != null) {
            await tokenService.saveUserId(user.id);
            return user;
          }
          throw Exception('Profil ma\'lumotlarini yuklab bo\'lmadi');
        }
        throw Exception('Token topilmadi');
      } else {
        throw Exception(_extractError(response, 'Login failed'));
      }
    } on OtpRequiredException {
      rethrow;
    } catch (e) {
      developer.log('Login catch xatolik: $e', name: 'AUTH');
      rethrow;
    }
  }

  @override
  Future<Employee> verifyOtp(String tempAuthToken, String otp) async {
    developer.log('verifyOtp boshlandi', name: 'AUTH');
    final response = await client.post(
      Uri.parse(ApiConstants.verifyOtp),
      headers: {
        'Content-Type': 'application/json',
        'accept': 'application/json',
      },
      body: jsonEncode({'temp_auth_token': tempAuthToken, 'otp': otp}),
    );

    developer.log('verifyOtp status: ${response.statusCode}', name: 'AUTH');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      final rawToken = data['access_token']?.toString();
      if (rawToken == null || rawToken.isEmpty) throw Exception('Token topilmadi');

      final token = rawToken.startsWith('Bearer ') ? rawToken.substring(7) : rawToken;

      await tokenService.saveToken(token);

      if (data['refresh_token'] != null) {
        await tokenService.saveRefreshToken(data['refresh_token'].toString());
      }
      if (data['device_id'] != null) {
        await tokenService.saveDeviceId(data['device_id'].toString());
      }

      final user = await _fetchUserProfile(token);
      if (user != null) {
        await tokenService.saveUserId(user.id);
        return user;
      }
      throw Exception('Profil ma\'lumotlarini yuklab bo\'lmadi');
    }

    throw Exception(_extractError(response, 'OTP noto\'g\'ri'));
  }

  @override
  Future<Employee?> getCurrentUser() async {
    final token = await tokenService.getToken();
    if (token == null) return null;
    return _fetchUserProfile(token);
  }

  String? _extractUserIdFromToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final payload = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(payload));
      final data = jsonDecode(decoded) as Map<String, dynamic>;
      final sub = data['sub'] ?? data['user_id'] ?? data['id'];
      return sub?.toString();
    } catch (_) {
      return null;
    }
  }

  Future<Employee?> _fetchUserProfile(String token) async {
    try {
      final userId = _extractUserIdFromToken(token);
      final url = userId != null ? '$baseUrl/users/$userId' : '$baseUrl/users/me';
      developer.log('getUserProfile url: $url', name: 'AUTH');

      final response = await client.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      developer.log('getUserProfile status: ${response.statusCode}', name: 'AUTH');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final avatarUrl = _buildImageUrl(data['avatar_url']);

        final firstName = data['first_name']?.toString().trim() ?? '';
        final lastName = data['last_name']?.toString().trim() ?? '';
        final fullName = data['full_name']?.toString().trim() ?? '';
        final name = fullName.isNotEmpty
            ? fullName
            : [firstName, lastName].where((s) => s.isNotEmpty).join(' ');

        final employee = Employee(
          id: (data['id'] ?? '').toString(),
          name: name.isNotEmpty ? name : 'Xodim',
          email: data['email'],
          phone: data['phone'],
          position: data['position'] ?? 'Employee',
          shiftType: _parseWorkType(data['work_type'] ?? data['shift_type']),
          role: _parseRole(data['role']),
          baseSalary: (data['base_salary'] ?? 0).toDouble(),
          expectedMonthlyHours:
              (data['expected_monthly_hours'] as num?)?.toInt(),
          profileImageUrl: avatarUrl,
          token: token,
        );

        _logUserSession(employee, token, data['role']?.toString());
        return employee;
      }

      developer.log('getUserProfile xatolik: ${response.body}', name: 'AUTH');
      return null;
    } catch (e) {
      developer.log('getUserProfile exception: $e', name: 'AUTH');
      return null;
    }
  }

  @override
  Future<Employee> updateProfile(
      {String? name, String? email, String? phone}) async {
    final token = await tokenService.getToken();
    if (token == null) throw Exception('Autentifikatsiya topilmadi');

    final body = <String, dynamic>{};
    if (name != null) body['full_name'] = name;
    if (email != null) body['email'] = email;
    if (phone != null) body['phone'] = phone;

    final response = await client.patch(
      Uri.parse('$baseUrl/users/me'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    developer.log('updateProfile status: ${response.statusCode}', name: 'AUTH');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final updated = await getCurrentUser();
      if (updated != null) return updated;
    }

    throw Exception(_extractError(response, 'Profilni yangilashda xatolik'));
  }

  @override
  Future<void> logout() async {
    developer.log('Logout boshlandi', name: 'AUTH');
    try {
      final token = await tokenService.getToken();
      if (token != null) {
        await client.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: {
            'Authorization': 'Bearer $token',
            'accept': 'application/json',
          },
        );
      }
    } catch (e) {
      developer.log('Logout server error: $e', name: 'AUTH');
    } finally {
      await tokenService.deleteToken();
      developer.log('Token o\'chirildi', name: 'AUTH');
    }
  }

  void _logUserSession(Employee user, String token, String? rawRole) {
    // JWT payload decode
    String jwtPayload = '(decode xatolik)';
    try {
      final parts = token.split('.');
      if (parts.length == 3) {
        final decoded = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
        jwtPayload = decoded;
      }
    } catch (_) {}

    final roleLabel = user.isAdmin
        ? 'ADMIN'
        : user.isHR
            ? 'HR MENEJER'
            : 'XODIM';

    developer.log(
      '\n╔══════════════════════════════════════╗\n'
      '║      KIRGAN FOYDALANUVCHI            ║\n'
      '╠══════════════════════════════════════╣\n'
      '║  Ism      : ${user.name}\n'
      '║  ID       : ${user.id}\n'
      '║  Rol      : $roleLabel  (raw: "$rawRole")\n'
      '║  isAdmin  : ${user.isAdmin}\n'
      '║  isHR     : ${user.isHR}\n'
      '║  Email    : ${user.email ?? "-"}\n'
      '║  Lavozim  : ${user.position}\n'
      '╠══════════════════════════════════════╣\n'
      '║  JWT: $jwtPayload\n'
      '╚══════════════════════════════════════╝',
      name: 'AUTH_CHECK',
    );
  }

  String? _buildImageUrl(dynamic value) {
    if (value == null) return null;
    final url = value.toString().trim();
    if (url.isEmpty) return null;
    if (url.startsWith('http')) return url;
    // baseUrl: 'https://host/api/v1' → 'https://host'
    final uri = Uri.parse(baseUrl);
    final host = '${uri.scheme}://${uri.host}';
    return '$host$url';
  }

  ShiftType _parseWorkType(dynamic value) {
    switch (value?.toString()) {
      case 'part_time':
        return ShiftType.partTime;
      case 'remote':
        return ShiftType.remote;
      default:
        return ShiftType.fullTime;
    }
  }

  UserRole _parseRole(dynamic value) {
    switch (value?.toString()) {
      case 'admin':
        return UserRole.admin;
      case 'hr_manager':
      case 'hr':
        return UserRole.hrManager;
      default:
        return UserRole.employee;
    }
  }

  String _extractError(http.Response response, String fallback) {
    try {
      final data = jsonDecode(response.body);
      if (data['detail'] != null) {
        return data['detail'] is List
            ? data['detail'][0]['msg']
            : data['detail'].toString();
      }
    } catch (_) {
      if (response.body.isNotEmpty) return response.body;
    }
    return '$fallback (${response.statusCode})';
  }
}