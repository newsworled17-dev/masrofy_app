import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/local/local_database_providers.dart';
import '../../../insights/domain/insights_models.dart';
import '../../../onboarding/presentation/providers/setup_providers.dart';
import '../../application/flutter_local_notification_scheduler_service.dart';
import '../../application/noop_notification_scheduler_service.dart';
import '../../application/notification_scheduler_service.dart';
import '../../data/drift_notification_repository.dart';
import '../../data/drift_notification_record_repository.dart';
import '../../data/shared_preferences_notification_repository.dart';
import '../../data/shared_preferences_notification_record_repository.dart';
import '../../domain/notification_preferences.dart';
import '../../domain/notification_record.dart';
import '../../domain/notification_record_repository.dart';
import '../../domain/notification_repository.dart';
import '../../domain/notification_rules_engine.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final setupRepository = ref.watch(setupRepositoryProvider);
  if (kIsWeb) {
    return SharedPreferencesNotificationRepository(setupRepository);
  }

  return DriftNotificationRepository(
    ref.watch(appDatabaseProvider),
    setupRepository,
  );
});

final notificationRecordRepositoryProvider =
    Provider<NotificationRecordRepository>((ref) {
      if (kIsWeb) {
        return SharedPreferencesNotificationRecordRepository();
      }

      return DriftNotificationRecordRepository(ref.watch(appDatabaseProvider));
    });

final notificationPreferencesProvider = StreamProvider<NotificationPreferences>(
  (ref) {
    return ref.watch(notificationRepositoryProvider).watchPreferences();
  },
);

final notificationSchedulerProvider = Provider<NotificationSchedulerService>((
  ref,
) {
  if (kIsWeb) {
    return const NoopNotificationSchedulerService();
  }

  return FlutterLocalNotificationSchedulerService();
});

final notificationPermissionProvider =
    FutureProvider<NotificationPermissionStatus>((ref) async {
      final scheduler = ref.watch(notificationSchedulerProvider);
      await scheduler.initialize();
      return scheduler.permissionStatus();
    });

final scheduledNotificationsProvider = StreamProvider<List<NotificationRecord>>(
  (ref) {
    return ref
        .watch(notificationRecordRepositoryProvider)
        .watchScheduledNotifications();
  },
);

final notificationHistoryProvider = StreamProvider<List<NotificationRecord>>((
  ref,
) {
  return ref
      .watch(notificationRecordRepositoryProvider)
      .watchNotificationHistory();
});

final notificationOpenedPayloadProvider = StreamProvider<String>((ref) async* {
  final scheduler = ref.watch(notificationSchedulerProvider);
  await scheduler.initialize();
  yield* scheduler.openedPayloads;
});

final notificationRulesEngineProvider = Provider<NotificationRulesEngine>((
  ref,
) {
  return const NotificationRulesEngine();
});

final notificationControllerProvider = Provider<NotificationController>((ref) {
  return NotificationController(ref);
});

class NotificationController {
  NotificationController(this._ref);

  final Ref _ref;

  Future<NotificationPermissionStatus> requestPermission() async {
    final status = await _ref
        .read(notificationSchedulerProvider)
        .requestPermission();
    _ref.invalidate(notificationPermissionProvider);
    return status;
  }

  Future<NotificationPermissionStatus> setDailyReminderEnabled(
    bool enabled,
  ) async {
    final repository = _ref.read(notificationRepositoryProvider);
    final scheduler = _ref.read(notificationSchedulerProvider);
    final current = await repository.loadPreferences();
    var status = await _ref.read(notificationPermissionProvider.future);

    if (enabled && status != NotificationPermissionStatus.granted) {
      status = await scheduler.requestPermission();
      _ref.invalidate(notificationPermissionProvider);
    }

    final updated = current.copyWith(
      dailyReminderEnabled:
          enabled && status == NotificationPermissionStatus.granted,
      updatedAt: DateTime.now(),
    );
    await repository.savePreferences(updated);
    if (updated.dailyReminderEnabled) {
      await scheduler.scheduleDailyReminder(updated);
      await _upsertScheduledReminder(updated);
    } else {
      await scheduler.cancelDailyReminder();
      await _ref
          .read(notificationRecordRepositoryProvider)
          .clearScheduledDailyReminder();
    }

    return status;
  }

  Future<void> setDailyReminderTime(int minutesSinceMidnight) async {
    final repository = _ref.read(notificationRepositoryProvider);
    final scheduler = _ref.read(notificationSchedulerProvider);
    final current = await repository.loadPreferences();
    final updated = current.copyWith(
      dailyReminderMinutesSinceMidnight: minutesSinceMidnight,
      updatedAt: DateTime.now(),
    );

    await repository.savePreferences(updated);
    if (updated.dailyReminderEnabled &&
        await scheduler.permissionStatus() ==
            NotificationPermissionStatus.granted) {
      await scheduler.scheduleDailyReminder(updated);
      await _upsertScheduledReminder(updated);
    }
  }

  Future<NotificationPermissionStatus> setBudgetWarningEnabled(
    bool enabled,
  ) async {
    final repository = _ref.read(notificationRepositoryProvider);
    final scheduler = _ref.read(notificationSchedulerProvider);
    final current = await repository.loadPreferences();
    var status = await _ref.read(notificationPermissionProvider.future);

    if (enabled && status != NotificationPermissionStatus.granted) {
      status = await scheduler.requestPermission();
      _ref.invalidate(notificationPermissionProvider);
    }

    await repository.savePreferences(
      current.copyWith(
        budgetWarningEnabled:
            enabled && status == NotificationPermissionStatus.granted,
        updatedAt: DateTime.now(),
      ),
    );
    return status;
  }

  Future<void> syncDailyReminder(NotificationPreferences preferences) async {
    final scheduler = _ref.read(notificationSchedulerProvider);
    final status = await scheduler.permissionStatus();
    if (preferences.dailyReminderEnabled &&
        status == NotificationPermissionStatus.granted) {
      await scheduler.scheduleDailyReminder(preferences);
      await _upsertScheduledReminder(preferences);
    } else {
      await scheduler.cancelDailyReminder();
      await _ref
          .read(notificationRecordRepositoryProvider)
          .clearScheduledDailyReminder();
    }
  }

  Future<void> maybeShowBudgetWarning(InsightsSnapshot? snapshot) async {
    final preferences = await _ref
        .read(notificationRepositoryProvider)
        .loadPreferences();
    final status = await _ref
        .read(notificationSchedulerProvider)
        .permissionStatus();
    if (status != NotificationPermissionStatus.granted) {
      return;
    }

    final message = _ref
        .read(notificationRulesEngineProvider)
        .budgetWarningFor(
          snapshot: snapshot,
          preferences: preferences,
          now: DateTime.now(),
        );
    if (message == null) {
      return;
    }

    final shownAt = DateTime.now();
    await _ref
        .read(notificationSchedulerProvider)
        .showBudgetWarning(title: message.title, body: message.body);
    await _ref
        .read(notificationRecordRepositoryProvider)
        .recordBudgetWarningShown(
          title: message.title,
          body: message.body,
          shownAt: shownAt,
        );
    await _ref.read(notificationRepositoryProvider).markWarningShown(shownAt);
  }

  Future<void> markNotificationOpened(String payload) {
    return _ref
        .read(notificationRecordRepositoryProvider)
        .markNotificationOpened(payload);
  }

  Future<void> reconcileNotificationRecords() {
    return _ref
        .read(notificationRecordRepositoryProvider)
        .reconcileDueNotifications(DateTime.now());
  }

  Future<void> clearNotificationHistory() {
    return _ref.read(notificationRecordRepositoryProvider).clearHistory();
  }

  Future<void> _upsertScheduledReminder(NotificationPreferences preferences) {
    return _ref
        .read(notificationRecordRepositoryProvider)
        .upsertScheduledDailyReminder(
          title: 'سجل مصروف اليوم',
          body: 'دقيقة واحدة تكفي عشان الخطة تفضل محسوبة صح.',
          scheduledFor: _nextDailyTime(
            preferences.dailyReminderMinutesSinceMidnight,
          ),
        );
  }
}

DateTime _nextDailyTime(int minutesSinceMidnight) {
  final now = DateTime.now();
  final scheduled = DateTime(
    now.year,
    now.month,
    now.day,
    minutesSinceMidnight ~/ 60,
    minutesSinceMidnight % 60,
  );

  return scheduled.isAfter(now)
      ? scheduled
      : scheduled.add(const Duration(days: 1));
}
