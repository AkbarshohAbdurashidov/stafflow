import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/token_service.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final http.Client client;
  final TokenService tokenService;
  final String baseUrl = ApiConstants.baseUrl;

  NotificationRepositoryImpl({required this.client, required this.tokenService});

  Future<Map<String, String>> _getHeaders() async {
    final token = await tokenService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<List<AppNotification>> getNotifications({bool onlyUnread = false}) async {
    developer.log('getNotifications: onlyUnread=$onlyUnread', name: 'NOTIFICATION');
    final uri = Uri.parse('$baseUrl/notifications/').replace(
      queryParameters: onlyUnread ? {'only_unread': 'true'} : null,
    );
    final response = await client.get(uri, headers: await _getHeaders());
    developer.log('getNotifications status: ${response.statusCode}', name: 'NOTIFICATION');

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map(_mapToNotification).toList();
    } else {
      throw Exception('Bildirishnomalarni yuklashda xatolik (${response.statusCode})');
    }
  }

  @override
  Future<void> markAsRead(int notifId) async {
    developer.log('markAsRead: notifId=$notifId', name: 'NOTIFICATION');
    final response = await client.post(
      Uri.parse('$baseUrl/notifications/read/$notifId'),
      headers: await _getHeaders(),
    );
    if (response.statusCode != 200) {
      throw Exception('Bildirishnomani o\'qilgan deb belgilashda xatolik');
    }
  }

  @override
  Future<void> markAllAsRead() async {
    developer.log('markAllAsRead', name: 'NOTIFICATION');
    final response = await client.post(
      Uri.parse('$baseUrl/notifications/read-all'),
      headers: await _getHeaders(),
    );
    if (response.statusCode != 200) {
      throw Exception('Barcha bildirishnomalarni belgilashda xatolik');
    }
  }

  AppNotification _mapToNotification(dynamic json) {
    return AppNotification(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: _parseType(json['type']),
      isRead: json['is_read'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  NotificationType _parseType(String? type) {
    switch (type) {
      case 'warning': return NotificationType.warning;
      case 'error': return NotificationType.error;
      case 'success': return NotificationType.success;
      default: return NotificationType.info;
    }
  }
}
