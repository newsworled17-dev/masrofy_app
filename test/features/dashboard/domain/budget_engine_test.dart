import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/features/dashboard/domain/budget_engine.dart';

void main() {
  group('BudgetEngine', () {
    const engine = BudgetEngine();

    test('builds today allowance from cycle start instead of remaining days', () {
      final summary = engine.calculate(
        monthlyIncome: 30000,
        fixedCommitments: 0,
        plannedSaving: 0,
        spentSoFar: 0,
        daysRemaining: 16,
        daysInCycle: 30,
        cycleDay: 15,
      );

      expect(summary.monthlySpendable, 30000);
      expect(summary.baseDailyLimit, 1000);
      expect(summary.accruedAvailable, 15000);
      expect(summary.savedFromPreviousDays, 14000);
      expect(summary.dailyAvailable, 15000);
      expect(summary.statusLabel, 'عندك موفر من الأيام اللي فاتت');
    });

    test('uses saved balance from previous days before going negative', () {
      final summary = engine.calculate(
        monthlyIncome: 30000,
        fixedCommitments: 0,
        plannedSaving: 0,
        spentSoFar: 14500,
        spentBeforeToday: 13000,
        spentToday: 1500,
        daysRemaining: 16,
        daysInCycle: 30,
        cycleDay: 15,
      );

      expect(summary.baseDailyLimit, 1000);
      expect(summary.carryoverBalance, 1000);
      expect(summary.dailyAvailable, 500);
      expect(summary.currentDeficit, 0);
      expect(summary.statusLabel, 'ضمن الخطة');
    });

    test('shows a negative balance when spending exceeds saved amount', () {
      final summary = engine.calculate(
        monthlyIncome: 30000,
        fixedCommitments: 0,
        plannedSaving: 0,
        spentSoFar: 16500,
        spentBeforeToday: 14500,
        spentToday: 2000,
        daysRemaining: 16,
        daysInCycle: 30,
        cycleDay: 15,
      );

      expect(summary.carryoverBalance, -500);
      expect(summary.dailyAvailable, -1500);
      expect(summary.currentDeficit, 1500);
      expect(summary.statusLabel, 'أنت داخل عجز');
    });
  });
}
