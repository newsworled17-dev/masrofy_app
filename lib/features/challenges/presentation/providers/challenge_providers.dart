import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../achievements/presentation/providers/achievement_providers.dart';
import '../../../expenses/domain/expense_record.dart';
import '../../../expenses/presentation/providers/expense_providers.dart';
import '../../../onboarding/domain/setup_profile.dart';
import '../../../onboarding/presentation/providers/setup_providers.dart';
import '../../../savings/domain/savings_goal.dart';
import '../../../savings/presentation/providers/savings_providers.dart';
import '../../domain/challenge_engine.dart';
import '../../domain/challenge_models.dart';

final challengeEngineProvider = Provider<ChallengeEngine>((ref) {
  return const ChallengeEngine();
});

final challengesSnapshotProvider = Provider<ChallengesSnapshot?>((ref) {
  final profile = ref.watch(setupProfileProvider).whenOrNull(data: (item) => item);
  final achievements = ref.watch(achievementMetricsProvider);
  if (profile == null || achievements == null) {
    return null;
  }

  final now = DateTime.now();
  final expenses = ref
          .watch(
            expensesForDateRangeProvider(
              (start: DateTime(2000, 1, 1), end: _nextDay(now)),
            ),
          )
          .whenOrNull(data: (items) => items) ??
      const <ExpenseRecord>[];
  final savingsGoal = ref.watch(savingsGoalProvider);

  return ref
      .watch(challengeEngineProvider)
      .calculate(
        expenses: expenses,
        profile: profile,
        monthlyPlannedSaving: _plannedSaving(profile, savingsGoal),
        achievements: achievements,
        now: now,
      );
});

double _plannedSaving(SetupProfile profile, SavingsGoal? savingsGoal) {
  return savingsGoal?.monthlyPlannedSaving ??
      (profile.monthlyPlannedSaving > 0
          ? profile.monthlyPlannedSaving
          : profile.savingsGoalTargetAmount);
}

DateTime _nextDay(DateTime now) {
  return DateTime(now.year, now.month, now.day + 1);
}