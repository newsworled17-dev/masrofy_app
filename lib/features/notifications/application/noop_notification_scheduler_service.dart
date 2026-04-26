import '../domain/notification_preferences.dart';
import 'notification_scheduler_service.dart';

class NoopNotificationSchedulerService implements NotificationSchedulerService {
  const NoopNotificationSchedulerService();

  @override
  Stream<String> get openedPayloads => const Stream.empty();

  @override
  Future<void> initialize() async {}

  @override
  Future<NotificationPermissionStatus> permissionStatus() async {
    return NotificationPermissionStatus.unsupported;
  }

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    return NotificationPermissionStatus.unsupported;
  }

  @override
  Future<void> scheduleDailyReminder(
    NotificationPreferences preferences,
  ) async {}

  @override
  Future<void> cancelDailyReminder() async {}

  @override
  Future<void> showBudgetWarning({
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> cancelAllMasrofyNotifications() async {}
}
