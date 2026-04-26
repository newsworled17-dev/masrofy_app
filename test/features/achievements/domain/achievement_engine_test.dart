import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/features/achievements/domain/achievement_engine.dart';
import 'package:masrofy_app/features/achievements/domain/achievement_models.dart';
import 'package:masrofy_app/features/expenses/domain/expense_draft.dart';
import 'package:masrofy_app/features/expenses/domain/expense_record.dart';

import '../../../helpers/fake_setup_repository.dart';

void main() {
  group('AchievementEngine', () {
    const engine = AchievementEngine();

    test('returns zeroed metrics when there is no expense history', () {
      final metrics = engine.calculate(
        expenses: const [],
        profile: testSetupProfile(
          commitments: const [],
          savingsGoalTargetAmount: 0,
          monthlyPlannedSaving: 0,
        ),
        monthlyPlannedSaving: 0,
        now: DateTime(2026, 4, 15, 10),
      );

      expect(metrics.recordingStreak.currentStreak, 0);
      expect(metrics.recordingStreak.longestStreak, 0);
      expect(metrics.totalCompliantDays, 0);
      expect(metrics.bestWeek, isNull);
      expect(metrics.badges.where((badge) => badge.isUnlocked), isEmpty);
    });

    test('computes current and longest recording streak from expense days', () {
      final now = DateTime(2026, 4, 15, 10);
      final metrics = engine.calculate(
        expenses: [
          _record(8, 120),
          _record(9, 110),
          _record(10, 115),
          _record(11, 130),
          _record(13, 140),
          _record(14, 160),
          _record(15, 180),
        ],
        profile: testSetupProfile(
          commitments: const [],
          savingsGoalTargetAmount: 0,
          monthlyPlannedSaving: 0,
        ),
        monthlyPlannedSaving: 0,
        now: now,
      );

      expect(metrics.recordingStreak.currentStreak, 3);
      expect(metrics.recordingStreak.longestStreak, 4);
      expect(metrics.recordingStreak.totalActiveDays, 7);
      expect(metrics.recordingStreak.totalExpenses, 7);
      expect(metrics.recordingStreak.hasLoggedToday, isTrue);
    });

    test('computes compliance metrics, best week, and unlocks badges', () {
      final now = DateTime(2026, 4, 24, 12);
      final metrics = engine.calculate(
        expenses: [
          for (var day = 11; day <= 17; day++) _record(day, 600),
          for (var day = 18; day <= 24; day++) _record(day, 800),
        ],
        profile: testSetupProfile(
          monthlyIncome: 30000,
          commitments: const [],
          savingsGoalTargetAmount: 0,
          monthlyPlannedSaving: 0,
        ),
        monthlyPlannedSaving: 0,
        now: now,
      );

      expect(metrics.totalCompliantDays, 14);
      expect(metrics.longestComplianceStreak, 14);
      expect(metrics.totalSavedAmount, 4200);
      expect(metrics.bestWeek, isNotNull);
      expect(metrics.bestWeek!.savedAmount, 2800);
      expect(metrics.bestWeek!.isCompleteWeek, isTrue);

      final unlocked = metrics.badges
          .where((badge) => badge.isUnlocked)
          .map((badge) => badge.type)
          .toSet();
      expect(
        unlocked,
        containsAll({
          AchievementBadgeType.firstExpense,
          AchievementBadgeType.tenExpenses,
          AchievementBadgeType.threeDayRecordingStreak,
          AchievementBadgeType.firstSevenDaysRecordingStreak,
          AchievementBadgeType.firstHundredSaved,
          AchievementBadgeType.weekWithoutBudgetBreak,
        }),
      );
    });
  });
}

ExpenseRecord _record(int day, double amount) {
  final spentAt = DateTime(2026, 4, day, 12);
  return ExpenseRecord(
    id: day,
    amount: amount,
    category: ExpenseCategories.food,
    description: '',
    spentAt: spentAt,
    source: ExpenseEntrySource.manual,
    transcript: '',
    createdAt: spentAt,
  );
}