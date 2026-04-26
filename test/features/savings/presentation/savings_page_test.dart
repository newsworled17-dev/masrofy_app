import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/app/masrofy_app.dart';
import 'package:masrofy_app/features/expenses/presentation/providers/expense_providers.dart';
import 'package:masrofy_app/features/notifications/presentation/providers/notification_providers.dart';
import 'package:masrofy_app/features/onboarding/domain/setup_profile.dart';
import 'package:masrofy_app/features/onboarding/presentation/providers/setup_providers.dart';
import 'package:masrofy_app/features/savings/presentation/providers/savings_providers.dart';

import '../../../helpers/fake_expense_repository.dart';
import '../../../helpers/fake_expense_category_repository.dart';
import '../../../helpers/fake_notification_repository.dart';
import '../../../helpers/fake_savings_goal_repository.dart';
import '../../../helpers/fake_setup_repository.dart';

void main() {
  testWidgets('plan nav item opens goal and commitments page', (tester) async {
    await _pumpApp(tester, FakeSavingsGoalRepository(testSavingsGoal()));

    await tester.tap(find.text('الخطة').last);
    await tester.pumpAndSettle();

    expect(find.text('الخطة'), findsWidgets);
    expect(find.text('هدف التوفير • ممتاز'), findsOneWidget);
    expect(find.text('فاضل كام على الهدف'), findsOneWidget);
    expect(find.text('وفرت 3,000 من 12,000 جنيه'), findsOneWidget);
    expect(find.text('الالتزامات الثابتة'), findsOneWidget);
    expect(find.text('2 التزام • 5,200 جنيه شهريًا'), findsOneWidget);
    expect(find.text('إيجار'), findsOneWidget);
  });

  testWidgets('empty plan page saves a new goal', (tester) async {
    final repository = FakeSavingsGoalRepository();
    await _pumpApp(
      tester,
      repository,
      setupRepository: FakeSetupRepository(
        testSetupProfile(savingsGoalTargetAmount: 0, monthlyPlannedSaving: 0),
      ),
    );

    await tester.tap(find.text('الخطة').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-savings-editor')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('savings-target-field')),
      '20000',
    );
    await tester.enterText(
      find.byKey(const Key('savings-current-field')),
      '5000',
    );
    await tester.enterText(
      find.byKey(const Key('savings-monthly-field')),
      '2500',
    );
    await tester.tap(find.byKey(const Key('savings-save-button')));
    await tester.pumpAndSettle();

    expect(repository.goal, isNotNull);
    expect(repository.goal!.targetAmount, 20000);
    expect(repository.goal!.currentSavedAmount, 5000);
    expect(repository.goal!.monthlyPlannedSaving, 2500);
    expect(find.text('فاضل كام على الهدف'), findsOneWidget);
  });

  testWidgets('adding a commitment updates plan and home daily basis', (
    tester,
  ) async {
    final setupRepository = FakeSetupRepository(
      testSetupProfile(
        commitments: const [],
        savingsGoalTargetAmount: 0,
        monthlyPlannedSaving: 0,
      ),
    );
    await _pumpApp(
      tester,
      FakeSavingsGoalRepository(),
      setupRepository: setupRepository,
    );

    await tester.tap(find.text('الخطة').last);
    await tester.pumpAndSettle();
    expect(find.text('لسه مفيش التزامات ثابتة.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-commitment-editor')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('commitment-name-field')),
      'إيجار',
    );
    await tester.enterText(
      find.byKey(const Key('commitment-amount-field')),
      '3000',
    );
    await tester.tap(find.byKey(const Key('commitment-save-button')));
    await tester.pumpAndSettle();

    expect(setupRepository.profile!.commitments, hasLength(1));
    expect(setupRepository.profile!.commitments.first.name, 'إيجار');
    expect(setupRepository.profile!.commitments.first.amount, 3000);
    expect(
      find.text('1 التزام • 3,000 جنيه شهريًا', skipOffstage: false),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الرئيسية').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('التزامات 3,000 جنيه'), findsOneWidget);
  });

  testWidgets('editing and deleting a commitment updates stored setup', (
    tester,
  ) async {
    final setupRepository = FakeSetupRepository(
      testSetupProfile(
        commitments: const [FixedCommitment(name: 'إيجار', amount: 3000)],
        savingsGoalTargetAmount: 0,
        monthlyPlannedSaving: 0,
      ),
    );
    await _pumpApp(
      tester,
      FakeSavingsGoalRepository(),
      setupRepository: setupRepository,
    );

    await tester.tap(find.text('الخطة').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-commitment-0')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('commitment-amount-field')),
      '2500',
    );
    await tester.tap(find.byKey(const Key('commitment-save-button')));
    await tester.pumpAndSettle();

    expect(setupRepository.profile!.commitments.first.amount, 2500);
    expect(
      find.text('1 التزام • 2,500 جنيه شهريًا', skipOffstage: false),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('delete-commitment-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('commitment-delete-confirm')));
    await tester.pumpAndSettle();

    expect(setupRepository.profile!.commitments, isEmpty);
    expect(find.text('لسه مفيش التزامات ثابتة.'), findsOneWidget);
  });
}

Future<void> _pumpApp(
  WidgetTester tester,
  FakeSavingsGoalRepository savingsRepository, {
  FakeSetupRepository? setupRepository,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        setupRepositoryProvider.overrideWithValue(
          setupRepository ?? FakeSetupRepository(testSetupProfile()),
        ),
        expenseRepositoryProvider.overrideWithValue(FakeExpenseRepository()),
        savingsGoalRepositoryProvider.overrideWithValue(savingsRepository),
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
