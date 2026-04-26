import 'package:drift/drift.dart';

import '../../../core/data/local/app_database.dart';
import '../domain/notification_record.dart';
import '../domain/notification_record_repository.dart';

class DriftNotificationRecordRepository
    implements NotificationRecordRepository {
  const DriftNotificationRecordRepository(this._database);

  static const _dailyScheduledId = 'scheduled_daily_reminder';
  static const _dailyPayload = 'daily_reminder';
  static const _budgetPayload = 'budget_warning';

  final AppDatabase _database;

  @override
  Stream<List<NotificationRecord>> watchScheduledNotifications() {
    final query = _database.select(_database.notificationRecordRows)
      ..where(
        (row) => row.status.equals(MasrofyNotificationStatus.scheduled.name),
      )
      ..orderBy([(row) => OrderingTerm.asc(row.scheduledFor)]);
    return query.watch().map(_mapRows);
  }

  @override
  Stream<List<NotificationRecord>> watchNotificationHistory({int limit = 20}) {
    final query = _database.select(_database.notificationRecordRows)
      ..where(
        (row) =>
            row.status.equals(MasrofyNotificationStatus.scheduled.name).not(),
      )
      ..orderBy([(row) => OrderingTerm.desc(row.deliveredAt)])
      ..limit(limit);
    return query.watch().map(_mapRows);
  }

  @override
  Future<List<NotificationRecord>> loadScheduledNotifications() async {
    final query = _database.select(_database.notificationRecordRows)
      ..where(
        (row) => row.status.equals(MasrofyNotificationStatus.scheduled.name),
      )
      ..orderBy([(row) => OrderingTerm.asc(row.scheduledFor)]);
    return _mapRows(await query.get());
  }

  @override
  Future<List<NotificationRecord>> loadNotificationHistory({
    int limit = 20,
  }) async {
    final query = _database.select(_database.notificationRecordRows)
      ..where(
        (row) =>
            row.status.equals(MasrofyNotificationStatus.scheduled.name).not(),
      )
      ..orderBy([(row) => OrderingTerm.desc(row.deliveredAt)])
      ..limit(limit);
    return _mapRows(await query.get());
  }

  @override
  Future<void> upsertScheduledDailyReminder({
    required String title,
    required String body,
    required DateTime scheduledFor,
  }) {
    final now = DateTime.now();
    return _database
        .into(_database.notificationRecordRows)
        .insertOnConflictUpdate(
          NotificationRecordRowsCompanion(
            id: const Value(_dailyScheduledId),
            type: Value(MasrofyNotificationType.dailyReminder.name),
            title: Value(title),
            body: Value(body),
            payload: const Value(_dailyPayload),
            scheduledFor: Value(scheduledFor),
            deliveredAt: const Value(null),
            openedAt: const Value(null),
            status: Value(MasrofyNotificationStatus.scheduled.name),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  @override
  Future<void> clearScheduledDailyReminder() {
    return (_database.delete(
      _database.notificationRecordRows,
    )..where((row) => row.id.equals(_dailyScheduledId))).go();
  }

  @override
  Future<void> recordBudgetWarningShown({
    required String title,
    required String body,
    required DateTime shownAt,
  }) {
    return _database
        .into(_database.notificationRecordRows)
        .insert(
          NotificationRecordRowsCompanion.insert(
            id: 'budget_${shownAt.microsecondsSinceEpoch}',
            type: MasrofyNotificationType.budgetWarning.name,
            title: title,
            body: Value(body),
            payload: const Value(_budgetPayload),
            scheduledFor: const Value(null),
            deliveredAt: Value(shownAt),
            openedAt: const Value(null),
            status: MasrofyNotificationStatus.ignored.name,
            createdAt: shownAt,
            updatedAt: shownAt,
          ),
        );
  }

  @override
  Future<void> markNotificationOpened(String payload) async {
    final normalized = payload.trim().isEmpty ? _dailyPayload : payload.trim();
    final now = DateTime.now();
    final rows =
        await (_database.select(_database.notificationRecordRows)
              ..where((row) => row.payload.equals(normalized))
              ..orderBy([
                (row) => OrderingTerm.desc(row.deliveredAt),
                (row) => OrderingTerm.desc(row.scheduledFor),
              ])
              ..limit(1))
            .get();
    if (rows.isEmpty) {
      return;
    }

    final row = rows.first;
    await (_database.update(
      _database.notificationRecordRows,
    )..where((item) => item.id.equals(row.id))).write(
      NotificationRecordRowsCompanion(
        deliveredAt: Value(row.deliveredAt ?? row.scheduledFor ?? now),
        openedAt: Value(now),
        status: Value(MasrofyNotificationStatus.opened.name),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> reconcileDueNotifications(DateTime now) {
    return (_database.update(_database.notificationRecordRows)..where(
          (row) =>
              row.status.equals(MasrofyNotificationStatus.scheduled.name) &
              row.scheduledFor.isSmallerOrEqualValue(now),
        ))
        .write(
          NotificationRecordRowsCompanion(
            deliveredAt: Value(now),
            status: Value(MasrofyNotificationStatus.ignored.name),
            updatedAt: Value(now),
          ),
        );
  }

  @override
  Future<void> clearHistory() {
    return (_database.delete(_database.notificationRecordRows)..where(
          (row) =>
              row.status.equals(MasrofyNotificationStatus.scheduled.name).not(),
        ))
        .go();
  }
}

List<NotificationRecord> _mapRows(List<NotificationRecordRow> rows) {
  return rows.map(_fromRow).toList(growable: false);
}

NotificationRecord _fromRow(NotificationRecordRow row) {
  return NotificationRecord(
    id: row.id,
    type: _type(row.type),
    title: row.title,
    body: row.body,
    payload: row.payload,
    scheduledFor: row.scheduledFor,
    deliveredAt: row.deliveredAt,
    openedAt: row.openedAt,
    status: _status(row.status),
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

MasrofyNotificationType _type(String value) {
  return MasrofyNotificationType.values.firstWhere(
    (type) => type.name == value,
    orElse: () => MasrofyNotificationType.dailyReminder,
  );
}

MasrofyNotificationStatus _status(String value) {
  return MasrofyNotificationStatus.values.firstWhere(
    (status) => status.name == value,
    orElse: () => MasrofyNotificationStatus.ignored,
  );
}
