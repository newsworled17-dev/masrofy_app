import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/app/masrofy_app.dart';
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
  testWidgets('shows onboarding when setup is missing', (tester) async {
    await _pumpApp(tester, FakeSetupRepository());

    expect(find.text('مصروفي'), findsOneWidget);
    expect(find.text('إعداد أول خطة مالية'), findsOneWidget);
    expect(find.text('خلّي مصروفك واضح من أول يوم'), findsOneWidget);
    expect(find.text('المطلوب الوحيد الآن'), findsOneWidget);
    expect(find.text('يوم القبض'), findsNothing);
  });

  testWidgets('validates income before moving forward', (tester) async {
    await _pumpApp(tester, FakeSetupRepository());

    await tester.tap(find.byKey(const Key('onboarding-next')));
    await tester.pumpAndSettle();

    expect(find.text('اكتب مرتب أكبر من صفر'), findsOneWidget);
    expect(find.text('مرتبك الشهري كام؟'), findsOneWidget);
  });

  testWidgets('completes onboarding and opens dashboard', (tester) async {
    final repository = FakeSetupRepository();
    await _pumpApp(tester, repository);

    await tester.enterText(
      find.byKey(const Key('onboarding-income-field')),
      '15000',
    );
    await tester.tap(find.byKey(const Key('onboarding-next')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('onboarding-next')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('onboarding-complete')));
    await tester.pumpAndSettle();

    expect(repository.profile, isNotNull);
    expect(repository.profile!.monthlyIncome, 15000);
    expect(repository.profile!.salaryCycleStartDay, 1);
    expect(repository.profile!.savingsGoalTargetAmount, 0);
    expect(repository.profile!.monthlyPlannedSaving, 0);
    expect(find.text('مصروفي'), findsOneWidget);
    expect(find.text('15,000 جنيه'), findsOneWidget);
  });
}

Future<void> _pumpApp(
  WidgetTester tester,
  FakeSetupRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        setupRepositoryProvider.overrideWithValue(repository),
        expenseRepositoryProvider.overrideWithValue(FakeExpenseRepository()),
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
