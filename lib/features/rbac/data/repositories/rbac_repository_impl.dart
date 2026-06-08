import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/token_service.dart';
import '../../domain/entities/permission.dart';
import '../../domain/entities/role.dart';
import '../../domain/repositories/rbac_repository.dart';

class RbacRepositoryImpl implements RbacRepository {
  final http.Client client;
  final TokenService tokenService;
  final String baseUrl = ApiConstants.baseUrl;

  RbacRepositoryImpl({required this.client, required this.tokenService});

  Future<Map<String, String>> _getHeaders() async {
    final token = await tokenService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<List<Permission>> getPermissions() async {
    developer.log('getPermissions', name: 'RBAC');
    final response = await client.get(
      Uri.parse('$baseUrl/rbac/permissions'),
      headers: await _getHeaders(),
    );
    developer.log('getPermissions status: ${response.statusCode}', name: 'RBAC');
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map(_mapToPermission).toList();
    }
    if (response.statusCode == 403) {
      throw Exception('Ruxsat yo\'q: faqat admin ushbu ma\'lumotlarni ko\'ra oladi');
    }
    throw Exception(_extractError(response, 'Ruxsatlarni yuklashda xatolik (${response.statusCode})'));
  }

  @override
  Future<Permission> createPermission({required String name, String? description}) async {
    developer.log('createPermission: $name', name: 'RBAC');
    final response = await client.post(
      Uri.parse('$baseUrl/rbac/permissions'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'name': name,
        if (description != null && description.isNotEmpty) 'description': description,
      }),
    );
    developer.log('createPermission status: ${response.statusCode}', name: 'RBAC');
    if (response.statusCode == 200 || response.statusCode == 201) {
      return _mapToPermission(jsonDecode(response.body));
    }
    throw Exception(_extractError(response, 'Ruxsat yaratishda xatolik'));
  }

  @override
  Future<List<Role>> getRoles() async {
    developer.log('getRoles', name: 'RBAC');
    final response = await client.get(
      Uri.parse('$baseUrl/rbac/roles'),
      headers: await _getHeaders(),
    );
    developer.log('getRoles status: ${response.statusCode}', name: 'RBAC');
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map(_mapToRole).toList();
    }
    if (response.statusCode == 403) {
      throw Exception('Ruxsat yo\'q: faqat admin ushbu ma\'lumotlarni ko\'ra oladi');
    }
    throw Exception(_extractError(response, 'Rollarni yuklashda xatolik (${response.statusCode})'));
  }

  @override
  Future<Role> createRole({required String name, String? description}) async {
    developer.log('createRole: $name', name: 'RBAC');
    final response = await client.post(
      Uri.parse('$baseUrl/rbac/roles'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'name': name,
        if (description != null && description.isNotEmpty) 'description': description,
      }),
    );
    developer.log('createRole status: ${response.statusCode}', name: 'RBAC');
    if (response.statusCode == 200 || response.statusCode == 201) {
      return _mapToRole(jsonDecode(response.body));
    }
    throw Exception(_extractError(response, 'Rol yaratishda xatolik'));
  }

  @override
  Future<void> assignPermissionsToRole({
    required int roleId,
    required List<int> permissionIds,
  }) async {
    developer.log('assignPermissionsToRole: roleId=$roleId, perms=$permissionIds', name: 'RBAC');
    final response = await client.post(
      Uri.parse('$baseUrl/rbac/roles/$roleId/permissions'),
      headers: await _getHeaders(),
      body: jsonEncode({'permission_ids': permissionIds}),
    );
    developer.log('assignPermissionsToRole status: ${response.statusCode}', name: 'RBAC');
    if (response.statusCode == 200 || response.statusCode == 201) return;
    throw Exception(_extractError(response, 'Ruxsatlarni biriktirishda xatolik'));
  }

  @override
  Future<void> assignRolesToUser({
    required int userId,
    required List<int> roleIds,
  }) async {
    developer.log('assignRolesToUser: userId=$userId, roles=$roleIds', name: 'RBAC');
    final response = await client.post(
      Uri.parse('$baseUrl/rbac/users/$userId/roles'),
      headers: await _getHeaders(),
      body: jsonEncode({'role_ids': roleIds}),
    );
    developer.log('assignRolesToUser status: ${response.statusCode}', name: 'RBAC');
    if (response.statusCode == 200 || response.statusCode == 201) return;
    throw Exception(_extractError(response, 'Foydalanuvchiga rol biriktirishda xatolik'));
  }

  Permission _mapToPermission(dynamic json) {
    return Permission(
      id: (json['id'] as num).toInt(),
      name: json['name'] ?? '',
      description: json['description'],
    );
  }

  Role _mapToRole(dynamic json) {
    final perms = json['permissions'];
    return Role(
      id: (json['id'] as num).toInt(),
      name: json['name'] ?? '',
      description: json['description'],
      permissions: perms is List ? perms.map(_mapToPermission).toList() : [],
    );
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