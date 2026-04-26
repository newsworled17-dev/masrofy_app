import 'notification_record.dart';

abstract interface class NotificationRecordRepository {
  Stream<List<NotificationRecord>> watchScheduledNotifications();

  Stream<List<NotificationRecord>> watchNotificationHistory({int limit = 20});

  Future<List<NotificationRecord>> loadScheduledNotifications();

  Future<List<NotificationRecord>> loadNotificationHistory({int limit = 20});

  Future<void> upsertScheduledDailyReminder({
    required String title,
    required String body,
    required DateTime scheduledFor,
  });

  Future<void> clearScheduledDailyReminder();

  Future<void> recordBudgetWarningShown({
    required String title,
    required String body,
    required DateTime shownAt,
  });

  Future<void> markNotificationOpened(String payload);

  Future<void> reconcileDueNotifications(DateTime now);

  Future<void> clearHistory();
}
