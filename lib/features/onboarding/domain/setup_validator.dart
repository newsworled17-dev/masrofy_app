import '../../dashboard/domain/budget_engine.dart';
import 'setup_profile.dart';

class SetupValidationResult {
  const SetupValidationResult({required this.errors, this.warning});

  final List<String> errors;
  final String? warning;

  bool get isValid => errors.isEmpty;
}

class SetupValidator {
  const SetupValidator({this.lowDailyAvailableThreshold = 180});

  final double lowDailyAvailableThreshold;

  SetupValidationResult validate(SetupProfile profile) {
    final errors = <String>[];

    if (profile.monthlyIncome <= 0) {
      errors.add('اكتب مرتب أكبر من صفر');
    }

    final dailyAvailable = _dailyAvailable(profile);
    final warning =
        errors.isEmpty && dailyAvailable < lowDailyAvailableThreshold
        ? 'ميزانية اليوم قليلة. تقدر تكمل عادي وتراجع الالتزامات أو هدف التوفير لاحقًا.'
        : null;

    return SetupValidationResult(errors: errors, warning: warning);
  }

  double _dailyAvailable(SetupProfile profile) {
    return const BudgetEngine()
        .calculate(
          monthlyIncome: profile.monthlyIncome,
          fixedCommitments: profile.fixedCommitmentsTotal,
          plannedSaving: profile.monthlyPlannedSaving,
          spentSoFar: 0,
          daysRemaining: 30,
          daysInCycle: 30,
          cycleDay: 1,
        )
        .dailyAvailable;
  }
}
