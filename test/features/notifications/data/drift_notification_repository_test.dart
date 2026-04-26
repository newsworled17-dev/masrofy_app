import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/core/data/local/app_database.dart';
import 'package:masrofy_app/features/notifications/data/drift_notification_repository.dart';
import 'package:masrofy_app/features/notifications/domain/notification_preferences.dart';

import '../../../helpers/fake_setup_repository.dart';

void main() {
  late AppDatabase database;
  late DriftNotificationRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftNotificationRepository(
      database,
      FakeSetupRepository(testSetupProfile()),
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('seeds preferences from onboarding reminder', () async {
    final preferences = await repository.loadPreferences();

    expect(preferences.dailyReminderEnabled, isTrue);
    expect(preferences.dailyReminderMinutesSinceMidnight, 20 * 60);
    expect(preferences.budgetWarningEnabled, isTrue);
  });

  test('saves and watches notification preferences', () async {
    final updated = NotificationPreferences.defaults().copyWith(
      dailyReminderEnabled: true,
      dailyReminderMinutesSinceMidnight: 21 * 60 + 30,
      budgetWarningEnabled: false,
      updatedAt: DateTime(2026, 4, 25, 21, 30),
    );

    await repository.savePreferences(updated);
    final saved = await repository.watchPreferences().first;

    expect(saved.dailyReminderEnabled, isTrue);
    expect(saved.dailyReminderMinutesSinceMidnight, 21 * 60 + 30);
    expect(saved.budgetWarningEnabled, isFalse);
  });

  test('marks budget warning as shown', () async {
    final shownAt = DateTime(2026, 4, 25, 18);

    await repository.markWarningShown(shownAt);
    final saved = await repository.loadPreferences();

    expect(saved.lastBudgetWarningShownAt, shownAt);
  });
}
