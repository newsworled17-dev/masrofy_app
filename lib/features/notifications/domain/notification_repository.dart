import 'notification_preferences.dart';

abstract interface class NotificationRepository {
  Stream<NotificationPreferences> watchPreferences();

  Future<NotificationPreferences> loadPreferences();

  Future<void> savePreferences(NotificationPreferences preferences);

  Future<void> markWarningShown(DateTime shownAt);
}
