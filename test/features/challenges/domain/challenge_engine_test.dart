import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/features/achievements/domain/achievement_engine.dart';
import 'package:masrofy_app/features/challenges/domain/challenge_engine.dart';
import 'package:masrofy_app/features/challenges/domain/challenge_models.dart';
import 'package:masrofy_app/features/expenses/domain/expense_draft.dart';
import 'package:masrofy_app/features/expenses/domain/expense_record.dart';

import '../../../helpers/fake_setup_repository.dart';

void main() {
  group('ChallengeEngine', () {
    const achievementEngine = AchievementEngine();
    const challengeEngine = ChallengeEngine();

    test('completes the 7-day commitment challenge from compliance streak', () {
      final expenses = <ExpenseRecord>[
        for (var day = 11; day <= 17; day++)
          _record(day, 600, ExpenseCategories.food),
      ];
      final profile = testSetupProfile(
        monthlyIncome: 30000,
        commitments: const [],
        savingsGoalTargetAmount: 0,
        monthlyPlannedSaving: 0,
      );
      final achievements = achievementEngine.calculate(
        expenses: expenses,
        profile: profile,
        monthlyPlannedSaving: 0,
        now: DateTime(2026, 4, 17, 12),
      );

      final snapshot = challengeEngine.calculate(
        expenses: expenses,
        profile: profile,
        monthlyPlannedSaving: 0,
        achievements: achievements,
        now: DateTime(2026, 4, 17, 12),
      );

      expect(snapshot.challenges.first.type, ChallengeType.sevenDayCommitment);
      expect(snapshot.challenges.first.isCompleted, isTrue);
      expect(snapshot.challenges.first.progressLabel, 'اليوم 7 من 7');
    });

    test('computes save amount this week challenge from weekly budget gap', () {
      final expenses = <ExpenseRecord>[
        _record(18, 800, ExpenseCategories.food),
        _record(19, 800, ExpenseCategories.food),
        _record(20, 800, ExpenseCategories.food),
        _record(21, 800, ExpenseCategories.food),
      ];
      final profile = testSetupProfile(
        monthlyIncome: 30000,
        commitments: const [],
        savingsGoalTargetAmount: 0,
        monthlyPlannedSaving: 0,
      );
      final achievements = achievementEngine.calculate(
        expenses: expenses,
        profile: profile,
        monthlyPlannedSaving: 0,
        now: DateTime(2026, 4, 21, 12),
      );

      final snapshot = challengeEngine.calculate(
        expenses: expenses,
        profile: profile,
        monthlyPlannedSaving: 0,
        achievements: achievements,
        now: DateTime(2026, 4, 21, 12),
      );
      final saveChallenge = snapshot.challenges.singleWhere(
        (challenge) => challenge.type == ChallengeType.saveAmountThisWeek,
      );

      expect(saveChallenge.currentValue, 800);
      expect(saveChallenge.isCompleted, isTrue);
      expect(saveChallenge.progressLabel, 'وفرت 800 من 300');
    });

    test('builds category reduction challenge from the previous week top category', () {
      final expenses = <ExpenseRecord>[
        _record(11, 300, ExpenseCategories.food),
        _record(12, 300, ExpenseCategories.food),
        _record(13, 100, ExpenseCategories.coffee),
        _record(18, 120, ExpenseCategories.food),
      ];
      final profile = testSetupProfile(
        monthlyIncome: 30000,
        commitments: const [],
        savingsGoalTargetAmount: 0,
        monthlyPlannedSaving: 0,
      );
      final achievements = achievementEngine.calculate(
        expenses: expenses,
        profile: profile,
        monthlyPlannedSaving: 0,
        now: DateTime(2026, 4, 18, 12),
      );

      final snapshot = challengeEngine.calculate(
        expenses: expenses,
        profile: profile,
        monthlyPlannedSaving: 0,
        achievements: achievements,
        now: DateTime(2026, 4, 18, 12),
      );
      final categoryChallenge = snapshot.challenges.singleWhere(
        (challenge) => challenge.type == ChallengeType.reduceTopCategory,
      );

      expect(categoryChallenge.isLocked, isFalse);
      expect(categoryChallenge.categoryName, ExpenseCategories.food);
      expect(categoryChallenge.targetValue, 510);
      expect(categoryChallenge.progressLabel, 'صرفت 120 من حد 510');
    });
  });
}

ExpenseRecord _record(int day, double amount, String category) {
  final spentAt = DateTime(2026, 4, day, 12);
  return ExpenseRecord(
    id: day * 10,
    amount: amount,
    category: category,
    description: '',
    spentAt: spentAt,
    source: ExpenseEntrySource.manual,
    transcript: '',
    createdAt: spentAt,
  );
}
