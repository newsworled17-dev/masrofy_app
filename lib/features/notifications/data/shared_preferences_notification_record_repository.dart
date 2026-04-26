import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/notification_record.dart';
import '../domain/notification_record_repository.dart';

class SharedPreferencesNotificationRecordRepository
    implements NotificationRecordRepository {
  SharedPreferencesNotificationRecordRepository({
    SharedPreferencesAsync? preferences,
  }) : _preferences = preferences ?? SharedPreferencesAsync();

  static const _recordsKey = 'masrofy_notification_records_v1';
  static const _dailyScheduledId = 'scheduled_daily_reminder';
  static const _dailyPayload = 'daily_reminder';
  static const _budgetPayload = 'budget_warning';

  final SharedPreferencesAsync _preferences;
  final _changes = StreamController<List<NotificationRecord>>.broadcast();

  @override
  Stream<List<NotificationRecord>> watchScheduledNotifications() async* {
    yield await loadScheduledNotifications();
    await for (final records in _changes.stream) {
      yield _scheduled(records);
    }
  }

  @override
  Stream<List<NotificationRecord>> watchNotificationHistory({
    int limit = 20,
  }) async* {
    yield await loadNotificationHistory(limit: limit);
    await for (final records in _changes.stream) {
      yield _history(records, limit);
    }
  }

  @override
  Future<List<NotificationRecord>> loadScheduledNotifications() async {
    return _scheduled(await _loadAll());
  }

  @override
  Future<List<NotificationRecord>> loadNotificationHistory({
    int limit = 20,
  }) async {
    return _history(await _loadAll(), limit);
  }

  @override
  Future<void> upsertScheduledDailyReminder({
    required String title,
    required String body,
    required DateTime scheduledFor,
  }) async {
    final records = await _loadAll();
    final now = DateTime.now();
    final scheduled = NotificationRecord(
      id: _dailyScheduledId,
      type: MasrofyNotificationType.dailyReminder,
      title: title,
      body: body,
      payload: _dailyPayload,
      scheduledFor: scheduledFor,
      status: MasrofyNotificationStatus.scheduled,
      createdAt: now,
      updatedAt: now,
    );
    await _saveAndEmit([
      scheduled,
      for (final record in records)
        if (record.id != _dailyScheduledId) record,
    ]);
  }

  @override
  Future<void> clearScheduledDailyReminder() async {
    final records = await _loadAll();
    await _saveAndEmit([
      for (final record in records)
        if (record.id != _dailyScheduledId) record,
    ]);
  }

  @override
  Future<void> recordBudgetWarningShown({
    required String title,
    required String body,
    required DateTime shownAt,
  }) async {
    final records = await _loadAll();
    await _saveAndEmit([
      NotificationRecord(
        id: 'budget_${shownAt.microsecondsSinceEpoch}',
        type: MasrofyNotificationType.budgetWarning,
        title: title,
        body: body,
        payload: _budgetPayload,
        deliveredAt: shownAt,
        status: MasrofyNotificationStatus.ignored,
        createdAt: shownAt,
        updatedAt: shownAt,
      ),
      ...records,
    ]);
  }

  @override
  Future<void> markNotificationOpened(String payload) async {
    final normalized = payload.trim().isEmpty ? _dailyPayload : payload.trim();
    final records = await _loadAll();
    final now = DateTime.now();
    var updatedOne = false;
    final updated = [
      for (final record in records)
        if (!updatedOne && record.payload == normalized)
          _opened(record, now).also(() => updatedOne = true)
        else
          record,
    ];
    await _saveAndEmit(updated);
  }

  @override
  Future<void> reconcileDueNotifications(DateTime now) async {
    final records = await _loadAll();
    await _saveAndEmit([
      for (final record in records)
        if (record.status == MasrofyNotificationStatus.scheduled &&
            record.scheduledFor != null &&
            !record.scheduledFor!.isAfter(now))
          NotificationRecord(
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
          )
        else
          record,
    ]);
  }

  @override
  Future<void> clearHistory() async {
    final records = await _loadAll();
    await _saveAndEmit(_scheduled(records));
  }

  Future<List<NotificationRecord>> _loadAll() async {
    final raw = await _preferences.getString(_recordsKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    final items = jsonDecode(raw) as List<Object?>;
    return [
      for (final item in items)
        if (item is Map<String, Object?>) _fromJson(item),
    ];
  }

  Future<void> _saveAndEmit(List<NotificationRecord> records) async {
    await _preferences.setString(
      _recordsKey,
      jsonEncode([for (final record in records) _toJson(record)]),
    );
    _changes.add(records);
  }
}

extension _Also<T> on T {
  T also(void Function() callback) {
    callback();
    return this;
  }
}

NotificationRecord _opened(NotificationRecord record, DateTime openedAt) {
  return NotificationRecord(
    id: record.id,
    type: record.type,
    title: record.title,
    body: record.body,
    payload: record.payload,
    scheduledFor: record.scheduledFor,
    deliveredAt: record.deliveredAt ?? record.scheduledFor ?? openedAt,
    openedAt: openedAt,
    status: MasrofyNotificationStatus.opened,
    createdAt: record.createdAt,
    updatedAt: openedAt,
  );
}

List<NotificationRecord> _scheduled(List<NotificationRecord> records) {
  return records
      .where((record) => record.status == MasrofyNotificationStatus.scheduled)
      .toList(growable: false)
    ..sort(
      (a, b) => (a.scheduledFor ?? a.updatedAt).compareTo(
        b.scheduledFor ?? b.updatedAt,
      ),
    );
}

List<NotificationRecord> _history(List<NotificationRecord> records, int limit) {
  return (records
          .where(
            (record) => record.status != MasrofyNotificationStatus.scheduled,
          )
          .toList(growable: false)
        ..sort(
          (a, b) => (b.deliveredAt ?? b.updatedAt).compareTo(
            a.deliveredAt ?? a.updatedAt,
          ),
        ))
      .take(limit)
      .toList(growable: false);
}

Map<String, Object?> _toJson(NotificationRecord record) {
  return {
    'id': record.id,
    'type': record.type.name,
    'title': record.title,
    'body': record.body,
    'payload': record.payload,
    'scheduledFor': record.scheduledFor?.toIso8601String(),
    'deliveredAt': record.deliveredAt?.toIso8601String(),
    'openedAt': record.openedAt?.toIso8601String(),
    'status': record.status.name,
    'createdAt': record.createdAt.toIso8601String(),
    'updatedAt': record.updatedAt.toIso8601String(),
  };
}

NotificationRecord _fromJson(Map<String, Object?> json) {
  return NotificationRecord(
    id: json['id'] as String? ?? '',
    type: _type(json['type']),
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
    payload: json['payload'] as String? ?? '',
    scheduledFor: _optionalDate(json['scheduledFor']),
    deliveredAt: _optionalDate(json['deliveredAt']),
    openedAt: _optionalDate(json['openedAt']),
    status: _status(json['status']),
    createdAt: _date(json['createdAt']),
    updatedAt: _date(json['updatedAt']),
  );
}

MasrofyNotificationType _type(Object? value) {
  return MasrofyNotificationType.values.firstWhere(
    (type) => type.name == value,
    orElse: () => MasrofyNotificationType.dailyReminder,
  );
}

MasrofyNotificationStatus _status(Object? value) {
  return MasrofyNotificationStatus.values.firstWhere(
    (status) => status.name == value,
    orElse: () => MasrofyNotificationStatus.ignored,
  );
}

DateTime _date(Object? value) {
  return switch (value) {
    String text => DateTime.tryParse(text) ?? DateTime.now(),
    _ => DateTime.now(),
  };
}

DateTime? _optionalDate(Object? value) {
  return switch (value) {
    String text => DateTime.tryParse(text),
    _ => null,
  };
}
