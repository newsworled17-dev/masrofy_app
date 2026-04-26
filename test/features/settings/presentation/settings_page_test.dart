import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/app/masrofy_app.dart';
import 'package:masrofy_app/core/ui/ui.dart';
import 'package:masrofy_app/features/expenses/presentation/providers/expense_providers.dart';
import 'package:masrofy_app/features/notifications/domain/notification_preferences.dart';
import 'package:masrofy_app/features/notifications/domain/notification_record.dart';
import 'package:masrofy_app/features/notifications/presentation/providers/notification_providers.dart';
import 'package:masrofy_app/features/onboarding/domain/salary_cycle.dart';
import 'package:masrofy_app/features/onboarding/presentation/providers/setup_providers.dart';
import 'package:masrofy_app/features/savings/presentation/providers/savings_providers.dart';
import 'package:masrofy_app/features/settings/presentation/providers/settings_providers.dart';

import '../../../helpers/fake_data_management_repository.dart';
import '../../../helpers/fake_expense_category_repository.dart';
import '../../../helpers/fake_expense_repository.dart';
import '../../../helpers/fake_notification_repository.dart';
import '../../../helpers/fake_savings_goal_repository.dart';
import '../../../helpers/fake_setup_repository.dart';

void main() {
  testWidgets('settings hub shows phase 8 sections', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byIcon(Icons.settings_outlined).last);
    await tester.pumpAndSettle();

    expect(find.text('الإعدادات'), findsWidgets);
    expect(find.byType(AppBottomNav), findsOneWidget);
    expect(find.text('المرتب ودورة القبض'), findsOneWidget);
    expect(find.text('الفئات'), findsOneWidget);
    expect(find.text('التنبيهات'), findsOneWidget);
    expect(find.text('إدارة البيانات'), findsOneWidget);
  });

  testWidgets('notifications page shows scheduled and history records', (
    tester,
  ) async {
    final recordRepository = FakeNotificationRecordRepository([
      NotificationRecord(
        id: 'scheduled_daily_reminder',
        type: MasrofyNotificationType.dailyReminder,
        title: 'سجل مصروف اليوم',
        body: 'دقيقة واحدة تكفي عشان الخطة تفضل محسوبة صح.',
        payload: 'daily_reminder',
        scheduledFor: DateTime(2026, 4, 26, 20),
        status: MasrofyNotificationStatus.scheduled,
        createdAt: DateTime(2026, 4, 26),
        updatedAt: DateTime(2026, 4, 26),
      ),
      NotificationRecord(
        id: 'old',
        type: MasrofyNotificationType.budgetWarning,
        title: 'خفف الصرف',
        body: 'الصرف قرب من ميزانية اليوم.',
        payload: 'budget_warning',
        deliveredAt: DateTime(2026, 4, 25, 12),
        status: MasrofyNotificationStatus.ignored,
        createdAt: DateTime(2026, 4, 25, 12),
        updatedAt: DateTime(2026, 4, 25, 12),
      ),
    ]);
    await _pumpApp(tester, recordRepository: recordRepository);

    await tester.tap(find.byIcon(Icons.settings_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('التنبيهات'));
    await tester.pumpAndSettle();

    expect(find.text('المجدولة'), findsOneWidget);
    expect(find.text('السجل'), findsOneWidget);
    expect(find.text('سجل مصروف اليوم'), findsWidgets);
    expect(find.text('خفف الصرف'), findsOneWidget);
    expect(find.textContaining('لم يتم فتحه'), findsOneWidget);
  });

  testWidgets('enabling daily reminder requests permission and saves', (
    tester,
  ) async {
    final repository = FakeNotificationRepository(
      NotificationPreferences.defaults().copyWith(dailyReminderEnabled: false),
    );
    final scheduler = FakeNotificationSchedulerService();
    final recordRepository = FakeNotificationRecordRepository();
    await _pumpApp(
      tester,
      repository: repository,
      scheduler: scheduler,
      recordRepository: recordRepository,
    );

    await tester.tap(find.byIcon(Icons.settings_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('التنبيهات'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('notification-daily-toggle')));
    await tester.pumpAndSettle();

    final saved = await repository.loadPreferences();
    final scheduled = await recordRepository.loadScheduledNotifications();
    expect(saved.dailyReminderEnabled, isTrue);
    expect(scheduler.dailyScheduled, isTrue);
    expect(scheduled, isNotEmpty);
  });

  testWidgets('income cycle settings updates home calculation', (tester) async {
    final setupRepository = FakeSetupRepository(testSetupProfile());
    await _pumpApp(tester, setupRepository: setupRepository);

    await tester.tap(find.byIcon(Icons.settings_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('المرتب ودورة القبض'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('income-amount-field')),
      '7000',
    );
    await tester.tap(find.text('أسبوعي'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('income-save-button')));
    await tester.pumpAndSettle();

    expect(setupRepository.profile!.monthlyIncome, 7000);
    expect(setupRepository.profile!.salaryCycle.type, SalaryCycleType.weekly);

    await tester.tap(find.byIcon(Icons.home_rounded).last);
    await tester.pumpAndSettle();
    expect(find.text('7,000 جنيه'), findsOneWidget);
  });

  testWidgets('category changes appear in expense capture sheet', (
    tester,
  ) async {
    final categories = FakeExpenseCategoryRepository();
    await _pumpApp(tester, categoryRepository: categories);

    await tester.tap(find.byIcon(Icons.settings_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('الفئات'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-category-editor')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('category-name-field')),
      'تعليم',
    );
    await tester.tap(find.byKey(const Key('category-save-button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('bottom-expense-capture')));
    await tester.pumpAndSettle();

    expect(find.text('تعليم'), findsWidgets);
  });

  testWidgets('reset all data returns to onboarding', (tester) async {
    final dataRepository = FakeDataManagementRepository();
    await _pumpApp(tester, dataRepository: dataRepository);

    await tester.tap(find.byIcon(Icons.settings_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إدارة البيانات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إعادة ضبط كل البيانات'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('data-confirm-button')));
    await tester.pumpAndSettle();

    expect(dataRepository.allReset, isTrue);
  });
}

Future<void> _pumpApp(
  WidgetTester tester, {
  FakeNotificationRepository? repository,
  FakeNotificationSchedulerService? scheduler,
  FakeNotificationRecordRepository? recordRepository,
  FakeExpenseCategoryRepository? categoryRepository,
  FakeSetupRepository? setupRepository,
  FakeDataManagementRepository? dataRepository,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        setupRepositoryProvider.overrideWithValue(
          setupRepository ?? FakeSetupRepository(testSetupProfile()),
        ),
        expenseRepositoryProvider.overrideWithValue(FakeExpenseRepository()),
        expenseCategoryRepositoryProvider.overrideWithValue(
          categoryRepository ?? FakeExpenseCategoryRepository(),
        ),
        savingsGoalRepositoryProvider.overrideWithValue(
          FakeSavingsGoalRepository(testSavingsGoal()),
        ),
        notificationRepositoryProvider.overrideWithValue(
          repository ?? FakeNotificationRepository(),
        ),
        notificationRecordRepositoryProvider.overrideWithValue(
          recordRepository ?? FakeNotificationRecordRepository(),
        ),
        notificationSchedulerProvider.overrideWithValue(
          scheduler ?? FakeNotificationSchedulerService(),
        ),
        dataManagementRepositoryProvider.overrideWithValue(
          dataRepository ?? FakeDataManagementRepository(),
        ),
      ],
      child: const MasrofyApp(),
    ),
  );
  await tester.pumpAndSettle();
}
