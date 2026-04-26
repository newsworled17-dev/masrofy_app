import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/app/masrofy_app.dart';
import 'package:masrofy_app/features/expenses/domain/expense_draft.dart';
import 'package:masrofy_app/features/expenses/domain/expense_record.dart';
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
  testWidgets('analysis nav opens insights page with primary decision', (
    tester,
  ) async {
    final now = DateTime.now();
    await _pumpApp(
      tester,
      expenses: [
        _record(amount: 5000, category: ExpenseCategories.food, spentAt: now),
        _record(amount: 120, category: ExpenseCategories.coffee, spentAt: now),
      ],
    );

    await tester.tap(find.byIcon(Icons.pie_chart_outline_rounded).first);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('insights-primary-decision')), findsOneWidget);
    expect(find.text('قرار اليوم'), findsOneWidget);
    expect(find.text('أكل أعلى فئة'), findsWidgets);
    expect(find.text('الملخص اليومي'), findsOneWidget);
    expect(find.text('الملخص الأسبوعي'), findsOneWidget);
    expect(find.text('الملخص الشهري'), findsOneWidget);
    expect(find.text('الصرف حسب الفئة'), findsOneWidget);
    expect(find.text(ExpenseCategories.food), findsWidgets);
  });

  testWidgets('insights can switch to achievements tab', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byIcon(Icons.pie_chart_outline_rounded).first);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('insights-tabs')), findsOneWidget);
    await tester.tap(find.text('إنجازاتي'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('achievements-view')), findsOneWidget);
    expect(find.byKey(const Key('achievements-streak-hero')), findsOneWidget);
    expect(
      find.byKey(const Key('achievements-current-challenge')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('achievements-badge-grid')), findsOneWidget);
  });

  testWidgets('home advice uses computed insight instead of static copy', (
    tester,
  ) async {
    final now = DateTime.now();
    await _pumpApp(tester, expenses: [_record(amount: 5000, spentAt: now)]);

    expect(find.text('نصيحة اليوم'), findsOneWidget);
    expect(find.text('سجل أول مصروف'), findsNothing);
    expect(find.text('كل مصروف هيساعد ميزانية اليوم تبقى أدق.'), findsNothing);
  });
}

Future<void> _pumpApp(
  WidgetTester tester, {
  List<ExpenseRecord> expenses = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        setupRepositoryProvider.overrideWithValue(
          FakeSetupRepository(
            testSetupProfile(
              savingsGoalTargetAmount: 0,
              monthlyPlannedSaving: 0,
            ),
          ),
        ),
        expenseRepositoryProvider.overrideWithValue(
          FakeExpenseRepository(expenses),
        ),
        savingsGoalRepositoryProvider.overrideWithValue(
          FakeSavingsGoalRepository(),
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

ExpenseRecord _record({
  required double amount,
  String category = ExpenseCategories.food,
  DateTime? spentAt,
}) {
  final date = spentAt ?? DateTime.now();
  return ExpenseRecord(
    id: amount.round(),
    amount: amount,
    category: category,
    description: '',
    spentAt: date,
    source: ExpenseEntrySource.manual,
    transcript: '',
    createdAt: date,
  );
}
