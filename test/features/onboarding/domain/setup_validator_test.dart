import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/features/onboarding/domain/setup_profile.dart';
import 'package:masrofy_app/features/onboarding/domain/setup_validator.dart';

void main() {
  const validator = SetupValidator();

  test('accepts a complete setup profile', () {
    final result = validator.validate(_profile());

    expect(result.isValid, isTrue);
    expect(result.warning, isNull);
  });

  test('requires a positive monthly income', () {
    final result = validator.validate(_profile(monthlyIncome: 0));

    expect(result.isValid, isFalse);
    expect(result.errors, contains('اكتب مرتب أكبر من صفر'));
  });

  test('does not require payday, commitments, or saving goal', () {
    final result = validator.validate(
      _profile(
        salaryCycleStartDay: 32,
        commitments: const [FixedCommitment(name: '', amount: 100)],
        savingsGoalTargetAmount: 0,
        monthlyPlannedSaving: 0,
      ),
    );

    expect(result.isValid, isTrue);
    expect(result.errors, isEmpty);
  });

  test('warns when the daily budget becomes too low', () {
    final result = validator.validate(
      _profile(monthlyIncome: 6000, monthlyPlannedSaving: 4000),
    );

    expect(result.isValid, isTrue);
    expect(result.warning, isNotNull);
  });

  test('copyWith updates commitments without changing setup fields', () {
    final profile = _profile();
    final updated = profile.copyWith(
      commitments: const [FixedCommitment(name: 'اشتراك', amount: 250)],
    );

    expect(updated.monthlyIncome, profile.monthlyIncome);
    expect(updated.salaryCycleStartDay, profile.salaryCycleStartDay);
    expect(updated.savingsGoalTargetAmount, profile.savingsGoalTargetAmount);
    expect(updated.monthlyPlannedSaving, profile.monthlyPlannedSaving);
    expect(updated.reminder.minutesSinceMidnight, 20 * 60);
    expect(updated.commitments, hasLength(1));
    expect(updated.fixedCommitmentsTotal, 250);
  });
}

SetupProfile _profile({
  double monthlyIncome = 15000,
  int salaryCycleStartDay = 1,
  List<FixedCommitment> commitments = const [
    FixedCommitment(name: 'إيجار', amount: 3000),
  ],
  double savingsGoalTargetAmount = 12000,
  double monthlyPlannedSaving = 3000,
}) {
  return SetupProfile(
    monthlyIncome: monthlyIncome,
    salaryCycleStartDay: salaryCycleStartDay,
    commitments: commitments,
    savingsGoalTargetAmount: savingsGoalTargetAmount,
    monthlyPlannedSaving: monthlyPlannedSaving,
    reminder: const ReminderPreference(
      enabled: true,
      minutesSinceMidnight: 20 * 60,
    ),
  );
}
