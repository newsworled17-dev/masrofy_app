import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/features/savings/domain/savings_goal.dart';
import 'package:masrofy_app/features/savings/domain/savings_plan_engine.dart';

void main() {
  group('SavingsPlanEngine', () {
    const engine = SavingsPlanEngine();
    final now = DateTime(2026, 4, 24);

    test('calculates progress and remaining amount', () {
      final summary = engine.calculate(
        goal: SavingsGoal(
          targetAmount: 10000,
          currentSavedAmount: 2500,
          monthlyPlannedSaving: 2500,
          startDate: now,
        ),
        monthlyIncome: 15000,
        fixedCommitments: 5000,
        spentSoFar: 1000,
        daysRemaining: 10,
        now: now,
      );

      expect(summary.progress, 0.25);
      expect(summary.remainingAmount, 7500);
      expect(summary.forecastDate, DateTime(2026, 7, 24));
      expect(summary.dailyBudgetImpact, 250);
      expect(summary.status, SavingsGoalStatus.excellent);
    });

    test('returns attention status when target date needs more saving', () {
      final summary = engine.calculate(
        goal: SavingsGoal(
          targetAmount: 10000,
          currentSavedAmount: 2000,
          monthlyPlannedSaving: 1000,
          startDate: now,
          targetDate: DateTime(2026, 6, 24),
        ),
        monthlyIncome: 15000,
        fixedCommitments: 5000,
        spentSoFar: 1000,
        daysRemaining: 10,
        now: now,
      );

      expect(summary.monthlyGap, 3000);
      expect(summary.status, SavingsGoalStatus.needsAttention);
    });

    test('returns unrealistic status when saving consumes the plan', () {
      final summary = engine.calculate(
        goal: SavingsGoal(
          targetAmount: 10000,
          currentSavedAmount: 1000,
          monthlyPlannedSaving: 9000,
          startDate: now,
        ),
        monthlyIncome: 10000,
        fixedCommitments: 2000,
        spentSoFar: 0,
        daysRemaining: 0,
        now: now,
      );

      expect(summary.dailyBudgetImpact, 9000);
      expect(summary.status, SavingsGoalStatus.unrealistic);
    });
  });
}
