import '../domain/notification_preferences.dart';

abstract interface class NotificationSchedulerService {
  Stream<String> get openedPayloads;

  Future<void> initialize();

  Future<NotificationPermissionStatus> permissionStatus();

  Future<NotificationPermissionStatus> requestPermission();

  Future<void> scheduleDailyReminder(NotificationPreferences preferences);

  Future<void> cancelDailyReminder();

  Future<void> showBudgetWarning({required String title, required String body});

  Future<void> cancelAllMasrofyNotifications();
}
