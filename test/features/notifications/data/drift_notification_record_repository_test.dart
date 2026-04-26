import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/core/data/local/app_database.dart';
import 'package:masrofy_app/features/notifications/data/drift_notification_record_repository.dart';
import 'package:masrofy_app/features/notifications/domain/notification_record.dart';

void main() {
  late AppDatabase database;
  late DriftNotificationRecordRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftNotificationRecordRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('stores scheduled reminder then reconciles it as ignored', () async {
    await repository.upsertScheduledDailyReminder(
      title: 'Daily reminder',
      body: 'Record today expense',
      scheduledFor: DateTime(2026, 4, 26, 20),
    );

    final scheduled = await repository.loadScheduledNotifications();
    expect(scheduled, hasLength(1));
    expect(scheduled.first.status, MasrofyNotificationStatus.scheduled);

    await repository.reconcileDueNotifications(DateTime(2026, 4, 26, 21));

    expect(await repository.loadScheduledNotifications(), isEmpty);
    final history = await repository.loadNotificationHistory();
    expect(history, hasLength(1));
    expect(history.first.status, MasrofyNotificationStatus.ignored);
    expect(history.first.deliveredAt, DateTime(2026, 4, 26, 21));
  });

  test('marks latest matching notification payload as opened', () async {
    await repository.upsertScheduledDailyReminder(
      title: 'Daily reminder',
      body: 'Record today expense',
      scheduledFor: DateTime(2026, 4, 26, 20),
    );
    await repository.reconcileDueNotifications(DateTime(2026, 4, 26, 21));

    await repository.markNotificationOpened('daily_reminder');

    final history = await repository.loadNotificationHistory();
    expect(history.first.status, MasrofyNotificationStatus.opened);
    expect(history.first.openedAt, isNotNull);
  });

  test('records budget warning directly in notification history', () async {
    await repository.recordBudgetWarningShown(
      title: 'Budget warning',
      body: 'Daily budget is close',
      shownAt: DateTime(2026, 4, 26, 12),
    );

    final history = await repository.loadNotificationHistory();
    expect(history, hasLength(1));
    expect(history.first.type, MasrofyNotificationType.budgetWarning);
    expect(history.first.status, MasrofyNotificationStatus.ignored);
    expect(history.first.deliveredAt, DateTime(2026, 4, 26, 12));
  });
}
