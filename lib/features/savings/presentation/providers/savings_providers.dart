import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/local/local_database_providers.dart';
import '../../../onboarding/domain/setup_profile.dart';
import '../../../onboarding/presentation/providers/setup_providers.dart';
import '../../data/drift_savings_goal_repository.dart';
import '../../data/shared_preferences_savings_goal_repository.dart';
import '../../domain/savings_goal.dart';
import '../../domain/savings_goal_repository.dart';
import '../../domain/savings_plan_engine.dart';

final savingsGoalRepositoryProvider = Provider<SavingsGoalRepository>((ref) {
  if (kIsWeb) {
    return SharedPreferencesSavingsGoalRepository();
  }

  return DriftSavingsGoalRepository(ref.watch(appDatabaseProvider));
});

final rawSavingsGoalProvider = StreamProvider<SavingsGoal?>((ref) {
  return ref.watch(savingsGoalRepositoryProvider).watchGoal();
});

final savingsGoalProvider = Provider<SavingsGoal?>((ref) {
  final savedGoal = ref
      .watch(rawSavingsGoalProvider)
      .whenOrNull(data: (goal) => goal);
  if (savedGoal != null) {
    return savedGoal;
  }

  final setupProfile = ref
      .watch(setupProfileProvider)
      .whenOrNull(data: (profile) => profile);
  return _fallbackGoalFromSetup(setupProfile);
});

final savingsPlanEngineProvider = Provider<SavingsPlanEngine>((ref) {
  return const SavingsPlanEngine();
});

SavingsGoal? _fallbackGoalFromSetup(SetupProfile? profile) {
  if (profile == null ||
      (profile.savingsGoalTargetAmount <= 0 &&
          profile.monthlyPlannedSaving <= 0)) {
    return null;
  }

  return SavingsGoal(
    targetAmount: profile.savingsGoalTargetAmount,
    currentSavedAmount: 0,
    monthlyPlannedSaving: profile.monthlyPlannedSaving,
    startDate: DateTime.now(),
  );
}
