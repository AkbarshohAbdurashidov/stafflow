import '../entities/app_notification.dart';

abstract class NotificationRepository {
  Future<List<AppNotification>> getNotifications({bool onlyUnread = false});
  Future<void> markAsRead(int notifId);
  Future<void> markAllAsRead();
}
