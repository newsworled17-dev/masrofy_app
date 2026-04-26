import 'package:drift/drift.dart';

import '../../../core/data/local/app_database.dart';
import '../../onboarding/domain/setup_repository.dart';
import '../domain/notification_preferences.dart';
import '../domain/notification_repository.dart';

class DriftNotificationRepository implements NotificationRepository {
  DriftNotificationRepository(this._database, this._setupRepository);

  final AppDatabase _database;
  final SetupRepository _setupRepository;

  @override
  Stream<NotificationPreferences> watchPreferences() {
    return (_database.select(_database.notificationPreferenceRows)
          ..where((row) => row.id.equals(1)))
        .watchSingleOrNull()
        .asyncMap((row) async {
          if (row != null) {
            return _fromRow(row);
          }

          final seed = await _seedPreferences();
          await savePreferences(seed);
          return seed;
        });
  }

  @override
  Future<NotificationPreferences> loadPreferences() async {
    final row = await (_database.select(
      _database.notificationPreferenceRows,
    )..where((row) => row.id.equals(1))).getSingleOrNull();
    if (row != null) {
      return _fromRow(row);
    }

    final seed = await _seedPreferences();
    await savePreferences(seed);
    return seed;
  }

  @override
  Future<void> savePreferences(NotificationPreferences preferences) {
    return _database
        .into(_database.notificationPreferenceRows)
        .insertOnConflictUpdate(
          NotificationPreferenceRowsCompanion(
            id: const Value(1),
            dailyReminderEnabled: Value(preferences.dailyReminderEnabled),
            dailyReminderMinutesSinceMidnight: Value(
              preferences.dailyReminderMinutesSinceMidnight,
            ),
            budgetWarningEnabled: Value(preferences.budgetWarningEnabled),
            lastBudgetWarningShownAt: Value(
              preferences.lastBudgetWarningShownAt,
            ),
            updatedAt: Value(preferences.updatedAt),
          ),
        );
  }

  @override
  Future<void> markWarningShown(DateTime shownAt) async {
    final current = await loadPreferences();
    await savePreferences(
      current.copyWith(lastBudgetWarningShownAt: shownAt, updatedAt: shownAt),
    );
  }

  Future<NotificationPreferences> _seedPreferences() async {
    final setup = await _setupRepository.loadProfile();
    if (setup == null) {
      return NotificationPreferences.defaults();
    }

    return NotificationPreferences(
      dailyReminderEnabled: setup.reminder.enabled,
      dailyReminderMinutesSinceMidnight: setup.reminder.minutesSinceMidnight,
      budgetWarningEnabled: true,
      lastBudgetWarningShownAt: null,
      updatedAt: DateTime.now(),
    );
  }
}

NotificationPreferences _fromRow(NotificationPreferenceRow row) {
  return NotificationPreferences(
    dailyReminderEnabled: row.dailyReminderEnabled,
    dailyReminderMinutesSinceMidnight: row.dailyReminderMinutesSinceMidnight,
    budgetWarningEnabled: row.budgetWarningEnabled,
    lastBudgetWarningShownAt: row.lastBudgetWarningShownAt,
    updatedAt: row.updatedAt,
  );
}
