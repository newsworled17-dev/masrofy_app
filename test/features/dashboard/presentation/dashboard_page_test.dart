import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/app/masrofy_app.dart';
import 'package:masrofy_app/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:masrofy_app/features/expenses/presentation/providers/expense_providers.dart';
import 'package:masrofy_app/features/notifications/presentation/providers/notification_providers.dart';
import 'package:masrofy_app/features/onboarding/presentation/providers/setup_providers.dart';
import 'package:masrofy_app/features/savings/presentation/providers/savings_providers.dart';

import '../../../helpers/fake_expense_repository.dart';
import '../../../helpers/fake_expense_category_repository.dart';
import '../../../helpers/fake_notification_repository.dart';
import '../../../helpers/fake_savings_goal_repository.dart';
import '../../../helpers/fake_setup_repository.dart';

void main() {
  testWidgets('dashboard shows the daily decision surface', (tester) async {
    await _pumpApp(tester);

    expect(find.text('مصروفي'), findsOneWidget);
    expect(find.text('نصيحة اليوم'), findsOneWidget);
    expect(find.text('ميزانية النهارده'), findsOneWidget);
    expect(find.text('المرتب'), findsOneWidget);
    expect(find.text('15,000 جنيه'), findsOneWidget);
    expect(find.text('ممتازة'), findsOneWidget);
    expect(find.text('صرف اليوم'), findsOneWidget);
    expect(find.text('لسه مفيش صرف النهارده'), findsOneWidget);
    expect(find.text('حد اليوم'), findsOneWidget);
    expect(find.text('الموفر السابق'), findsOneWidget);
    expect(find.text('المتاح الآن'), findsOneWidget);
    expect(find.textContaining('ميزانية اليوم'), findsWidgets);
    expect(find.text('سجل مصروف'), findsWidgets);
    expect(find.text('صندوق الطوارئ'), findsNothing);
    expect(find.text('آخر المصروفات'), findsOneWidget);
  });

  testWidgets('dashboard shows challenges panel and achievements shortcut', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.byKey(const Key('dashboard-challenges-panel')), findsOneWidget);
    expect(find.text('تحدياتك'), findsOneWidget);
    expect(find.byKey(const Key('dashboard-open-achievements')), findsOneWidget);
  });

  testWidgets('dashboard achievements shortcut opens the achievements tab', (
    tester,
  ) async {
    await _pumpApp(tester);

    final openAchievements = find.byKey(
      const Key('dashboard-open-achievements'),
    );
    await tester.ensureVisible(openAchievements);
    await tester.pumpAndSettle();
    await tester.tap(openAchievements);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('achievements-view')), findsOneWidget);
    expect(find.byKey(const Key('achievements-streak-hero')), findsOneWidget);
  });

  testWidgets('dashboard opens the expense capture sheet', (tester) async {
    await _pumpApp(tester);

    await _openCaptureSheet(tester);

    expect(find.text('سجل مصروف'), findsWidgets);
    expect(find.text('اضغط وتكلم'), findsOneWidget);
    expect(find.text('الكلام المسموع هيظهر هنا'), findsOneWidget);
    expect(find.byKey(const Key('expense-transcript-live')), findsOneWidget);
    expect(find.text('صوت'), findsNothing);
    expect(find.text('يدوي'), findsNothing);
    expect(find.text('حلل النص'), findsNothing);
    expect(find.byKey(const Key('expense-transcript-field')), findsNothing);
  });

  testWidgets('manual entry saves an expense and updates totals', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openCaptureSheet(tester);

    await tester.enterText(find.byKey(const Key('expense-amount-field')), '75');
    await tester.enterText(
      find.byKey(const Key('expense-description-field')),
      'سناك',
    );
    await tester.tap(find.text('أكل'));
    await tester.pumpAndSettle();

    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(find.text('أكل'), findsWidgets);
    expect(find.text('75 جنيه'), findsOneWidget);
  });

  testWidgets('empty amount blocks saving', (tester) async {
    await _pumpApp(tester);
    await _openCaptureSheet(tester);

    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(find.text('اكتب مبلغ أكبر من صفر'), findsOneWidget);
    expect(find.byKey(const Key('expense-save-button')), findsOneWidget);
  });

  testWidgets('dashboard can render the empty state', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          setupRepositoryProvider.overrideWithValue(
            FakeSetupRepository(testSetupProfile()),
          ),
          expenseRepositoryProvider.overrideWithValue(FakeExpenseRepository()),
          savingsGoalRepositoryProvider.overrideWithValue(
            FakeSavingsGoalRepository(testSavingsGoal()),
          ),
          notificationRepositoryProvider.overrideWithValue(
            FakeNotificationRepository(),
          ),
          notificationRecordRepositoryProvider.overrideWithValue(
            FakeNotificationRecordRepository(),
          ),
          notificationSchedulerProvider.overrideWithValue(
            FakeNotificationSchedulerService(),
          ),
          expenseCategoryRepositoryProvider.overrideWithValue(
            FakeExpenseCategoryRepository(),
          ),
          dashboardSnapshotProvider.overrideWith((ref) => null),
        ],
        child: const MasrofyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ابدأ خطة الشهر'), findsOneWidget);
    expect(find.text('سجل مصروف'), findsWidgets);
  });

  testWidgets('app renders in RTL direction', (tester) async {
    await _pumpApp(tester);

    final directionality = tester.widget<Directionality>(
      find.byType(Directionality).last,
    );
    expect(directionality.textDirection, TextDirection.rtl);
  });
}

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        setupRepositoryProvider.overrideWithValue(
          FakeSetupRepository(testSetupProfile()),
        ),
        expenseRepositoryProvider.overrideWithValue(FakeExpenseRepository()),
        savingsGoalRepositoryProvider.overrideWithValue(
          FakeSavingsGoalRepository(testSavingsGoal()),
        ),
        notificationRepositoryProvider.overrideWithValue(
          FakeNotificationRepository(),
        ),
        notificationRecordRepositoryProvider.overrideWithValue(
          FakeNotificationRecordRepository(),
        ),
        notificationSchedulerProvider.overrideWithValue(
          FakeNotificationSchedulerService(),
        ),
        expenseCategoryRepositoryProvider.overrideWithValue(
          FakeExpenseCategoryRepository(),
        ),
      ],
      child: const MasrofyApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openCaptureSheet(WidgetTester tester) async {
  final openButton = find.byKey(const Key('open-expense-capture'));
  await tester.ensureVisible(openButton);
  await tester.pumpAndSettle();
  await tester.drag(find.byType(Scrollable).first, const Offset(0, -160));
  await tester.pumpAndSettle();
  await tester.tap(openButton);
  await tester.pumpAndSettle();
}

Future<void> _tapSave(WidgetTester tester) async {
  final saveButton = find.byKey(const Key('expense-save-button'));
  await tester.ensureVisible(saveButton);
  await tester.pumpAndSettle();
  await tester.tap(saveButton);
}
