import 'dart:async';

import 'package:masrofy_app/features/notifications/application/notification_scheduler_service.dart';
import 'package:masrofy_app/features/notifications/domain/notification_preferences.dart';
import 'package:masrofy_app/features/notifications/domain/notification_record.dart';
import 'package:masrofy_app/features/notifications/domain/notification_record_repository.dart';
import 'package:masrofy_app/features/notifications/domain/notification_repository.dart';

class FakeNotificationRepository implements NotificationRepository {
  FakeNotificationRepository([NotificationPreferences? initial])
    : _preferences = initial ?? NotificationPreferences.defaults();

  NotificationPreferences _preferences;
  final _changes = StreamController<NotificationPreferences>.broadcast();

  @override
  Stream<NotificationPreferences> watchPreferences() async* {
    yield _preferences;
    yield* _changes.stream;
  }

  @override
  Future<NotificationPreferences> loadPreferences() async {
    return _preferences;
  }

  @override
  Future<void> savePreferences(NotificationPreferences preferences) async {
    _preferences = preferences;
    _changes.add(preferences);
  }

  @override
  Future<void> markWarningShown(DateTime shownAt) async {
    await savePreferences(
      _preferences.copyWith(
        lastBudgetWarningShownAt: shownAt,
        updatedAt: shownAt,
      ),
    );
  }
}

class FakeNotificationRecordRepository implements NotificationRecordRepository {
  FakeNotificationRecordRepository([
    List<NotificationRecord> initial = const [],
  ]) : _records = [...initial];

  final List<NotificationRecord> _records;
  final _changes = StreamController<List<NotificationRecord>>.broadcast();

  @override
  Stream<List<NotificationRecord>> watchScheduledNotifications() async* {
    yield await loadScheduledNotifications();
    await for (final _ in _changes.stream) {
      yield await loadScheduledNotifications();
    }
  }

  @override
  Stream<List<NotificationRecord>> watchNotificationHistory({
    int limit = 20,
  }) async* {
    yield await loadNotificationHistory(limit: limit);
    await for (final _ in _changes.stream) {
      yield await loadNotificationHistory(limit: limit);
    }
  }

  @override
  Future<List<NotificationRecord>> loadScheduledNotifications() async {
    return _records
        .where((record) => record.status == MasrofyNotificationStatus.scheduled)
        .toList(growable: false);
  }

  @override
  Future<List<NotificationRecord>> loadNotificationHistory({
    int limit = 20,
  }) async {
    return _records
        .where((record) => record.status != MasrofyNotificationStatus.scheduled)
        .take(limit)
        .toList(growable: false);
  }

  @override
  Future<void> upsertScheduledDailyReminder({
    required String title,
    required String body,
    required DateTime scheduledFor,
  }) async {
    _records.removeWhere((record) => record.id == 'scheduled_daily_reminder');
    _records.insert(
      0,
      NotificationRecord(
        id: 'scheduled_daily_reminder',
        type: MasrofyNotificationType.dailyReminder,
        title: title,
        body: body,
        payload: 'daily_reminder',
        scheduledFor: scheduledFor,
        status: MasrofyNotificationStatus.scheduled,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    _emit();
  }

  @override
  Future<void> clearScheduledDailyReminder() async {
    _records.removeWhere((record) => record.id == 'scheduled_daily_reminder');
    _emit();
  }

  @override
  Future<void> recordBudgetWarningShown({
    required String title,
    required String body,
    required DateTime shownAt,
  }) async {
    _records.insert(
      0,
      NotificationRecord(
        id: 'budget_${shownAt.microsecondsSinceEpoch}',
        type: MasrofyNotificationType.budgetWarning,
        title: title,
        body: body,
        payload: 'budget_warning',
        deliveredAt: shownAt,
        status: MasrofyNotificationStatus.ignored,
        createdAt: shownAt,
        updatedAt: shownAt,
      ),
    );
    _emit();
  }

  @override
  Future<void> markNotificationOpened(String payload) async {
    final index = _records.indexWhere((record) => record.payload == payload);
    if (index == -1) {
      return;
    }
    final record = _records[index];
    final now = DateTime.now();
    _records[index] = NotificationRecord(
      id: record.id,
      type: record.type,
      title: record.title,
      body: record.body,
      payload: record.payload,
      scheduledFor: record.scheduledFor,
      deliveredAt: record.deliveredAt ?? record.scheduledFor ?? now,
      openedAt: now,
      status: MasrofyNotificationStatus.opened,
      createdAt: record.createdAt,
      updatedAt: now,
    );
    _emit();
  }

  @override
  Future<void> reconcileDueNotifications(DateTime now) async {
    for (var index = 0; index < _records.length; index++) {
      final record = _records[index];
      if (record.status == MasrofyNotificationStatus.scheduled &&
          record.scheduledFor != null &&
          !record.scheduledFor!.isAfter(now)) {
        _records[index] = NotificationRecord(
          id: record.id,
          type: record.type,
          title: record.title,
          body: record.body,
          payload: record.payload,
          scheduledFor: record.scheduledFor,
          deliveredAt: record.scheduledFor,
          status: MasrofyNotificationStatus.ignored,
          createdAt: record.createdAt,
          updatedAt: now,
        );
      }
    }
    _emit();
  }

  @override
  Future<void> clearHistory() async {
    _records.removeWhere(
      (record) => record.status != MasrofyNotificationStatus.scheduled,
    );
    _emit();
  }

  void _emit() {
    _changes.add([..._records]);
  }
}

class FakeNotificationSchedulerService implements NotificationSchedulerService {
  FakeNotificationSchedulerService({
    this.status = NotificationPermissionStatus.granted,
  });

  NotificationPermissionStatus status;
  bool dailyScheduled = false;
  bool dailyCanceled = false;
  int warningCount = 0;
  final _opened = StreamController<String>.broadcast();

  @override
  Stream<String> get openedPayloads => _opened.stream;

  void emitOpened(String payload) => _opened.add(payload);

  @override
  Future<void> initialize() async {}

  @override
  Future<NotificationPermissionStatus> permissionStatus() async => status;

  @override
  Future<NotificationPermissionStatus> requestPermission() async => status;

  @override
  Future<void> scheduleDailyReminder(
    NotificationPreferences preferences,
  ) async {
    dailyScheduled = true;
  }

  @override
  Future<void> cancelDailyReminder() async {
    dailyCanceled = true;
  }

  @override
  Future<void> showBudgetWarning({
    required String title,
    required String body,
  }) async {
    warningCount++;
  }

  @override
  Future<void> cancelAllMasrofyNotifications() async {}
}
