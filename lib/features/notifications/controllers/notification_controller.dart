import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/database_providers.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/models/notification_model.dart';

class NotificationState {
  final List<NotificationModel> notifications;
  final bool isLoading;

  NotificationState({this.notifications = const [], this.isLoading = false});

  NotificationState copyWith({List<NotificationModel>? notifications, bool? isLoading}) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class NotificationController extends StateNotifier<NotificationState> {
  final Ref _ref;

  NotificationController(this._ref) : super(NotificationState()) {
    _ref.listen<AuthState>(
      authControllerProvider,
      (previous, next) {
        if (next.user != previous?.user) {
          loadNotifications();
        }
      },
      fireImmediately: true,
    );
  }

  Future<void> loadNotifications() async {
    final user = _ref.read(authControllerProvider).user;
    if (user == null) return;

    state = state.copyWith(isLoading: true);
    final repo = _ref.read(notificationRepositoryProvider);
    final list = await repo.getNotifications(user.id!);
    state = NotificationState(notifications: list, isLoading: false);
  }

  Future<void> markAsRead(int notificationId) async {
    final repo = _ref.read(notificationRepositoryProvider);
    await repo.markAsRead(notificationId);
    await loadNotifications();
  }

  Future<void> markAllAsRead() async {
    final user = _ref.read(authControllerProvider).user;
    if (user == null) return;

    final repo = _ref.read(notificationRepositoryProvider);
    await repo.markAllAsRead(user.id!);
    await loadNotifications();
  }

  Future<void> deleteNotification(int notificationId) async {
    final repo = _ref.read(notificationRepositoryProvider);
    await repo.deleteNotification(notificationId);
    await loadNotifications();
  }

  Future<void> clearAllNotifications() async {
    final user = _ref.read(authControllerProvider).user;
    if (user == null) return;

    final repo = _ref.read(notificationRepositoryProvider);
    await repo.deleteAllNotifications(user.id!);
    await loadNotifications();
  }
}

final notificationControllerProvider = StateNotifierProvider<NotificationController, NotificationState>((ref) {
  return NotificationController(ref);
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final state = ref.watch(notificationControllerProvider);
  return state.notifications.where((n) => !n.isRead).length;
});
