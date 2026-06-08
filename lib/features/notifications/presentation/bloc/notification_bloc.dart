import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';

// ─── Events ───────────────────────────────────────────────────────────────────
abstract class NotificationEvent {}

class NotificationsFetchRequested extends NotificationEvent {
  final bool onlyUnread;
  NotificationsFetchRequested({this.onlyUnread = false});
}

class NotificationMarkReadRequested extends NotificationEvent {
  final int notifId;
  NotificationMarkReadRequested(this.notifId);
}

class NotificationMarkAllReadRequested extends NotificationEvent {}

class NotificationPollingStarted extends NotificationEvent {}

class NotificationPollingTick extends NotificationEvent {}

// ─── State ────────────────────────────────────────────────────────────────────
const _absent = Object();

class NotificationState {
  final List<AppNotification> notifications;
  final bool isLoading;
  final String? errorMessage;
  final bool onlyUnread;

  const NotificationState({
    this.notifications = const [],
    this.isLoading = false,
    this.errorMessage,
    this.onlyUnread = false,
  });

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  NotificationState copyWith({
    List<AppNotification>? notifications,
    bool? isLoading,
    Object? errorMessage = _absent,
    bool? onlyUnread,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage == _absent ? this.errorMessage : errorMessage as String?,
      onlyUnread: onlyUnread ?? this.onlyUnread,
    );
  }
}

// ─── BLoC ─────────────────────────────────────────────────────────────────────
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationRepository repository;
  Timer? _pollingTimer;

  NotificationBloc({required this.repository}) : super(const NotificationState()) {
    on<NotificationsFetchRequested>(_onFetchRequested);
    on<NotificationMarkReadRequested>(_onMarkRead);
    on<NotificationMarkAllReadRequested>(_onMarkAllRead);
    on<NotificationPollingStarted>(_onPollingStarted);
    on<NotificationPollingTick>(_onPollingTick);
  }

  Future<void> _onFetchRequested(
      NotificationsFetchRequested event, Emitter<NotificationState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null, onlyUnread: event.onlyUnread));
    try {
      final notifications = await repository.getNotifications(onlyUnread: event.onlyUnread);
      emit(state.copyWith(notifications: notifications, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> _onMarkRead(
      NotificationMarkReadRequested event, Emitter<NotificationState> emit) async {
    // Optimistic update
    final updated = state.notifications.map((n) {
      return n.id == event.notifId ? n.copyWith(isRead: true) : n;
    }).toList();
    emit(state.copyWith(notifications: updated));

    try {
      await repository.markAsRead(event.notifId);
    } catch (_) {
      // Revert on failure
      final reverted = state.notifications.map((n) {
        return n.id == event.notifId ? n.copyWith(isRead: false) : n;
      }).toList();
      emit(state.copyWith(notifications: reverted));
    }
  }

  Future<void> _onMarkAllRead(
      NotificationMarkAllReadRequested event, Emitter<NotificationState> emit) async {
    final updated = state.notifications.map((n) => n.copyWith(isRead: true)).toList();
    emit(state.copyWith(notifications: updated));

    try {
      await repository.markAllAsRead();
    } catch (e) {
      // Refresh from server on failure
      add(NotificationsFetchRequested(onlyUnread: state.onlyUnread));
    }
  }

  void _onPollingStarted(NotificationPollingStarted event, Emitter<NotificationState> emit) {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!isClosed) add(NotificationPollingTick());
    });
    add(NotificationsFetchRequested(onlyUnread: state.onlyUnread));
  }

  Future<void> _onPollingTick(
      NotificationPollingTick event, Emitter<NotificationState> emit) async {
    try {
      final notifications = await repository.getNotifications(onlyUnread: state.onlyUnread);
      emit(state.copyWith(notifications: notifications));
    } catch (_) {
      // Silent failure on background poll
    }
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    return super.close();
  }
}
