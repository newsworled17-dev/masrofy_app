import 'salary_cycle.dart';

class SetupProfile {
  SetupProfile({
    required this.monthlyIncome,
    required int salaryCycleStartDay,
    SalaryCyclePreference? salaryCycle,
    required this.commitments,
    required this.savingsGoalTargetAmount,
    required this.monthlyPlannedSaving,
    required this.reminder,
  }) : salaryCycle =
           salaryCycle ??
           SalaryCyclePreference(
             type: SalaryCycleType.monthly,
             monthlyStartDay: salaryCycleStartDay,
             anchorDate: DateTime(2000),
           );

  final double monthlyIncome;
  final SalaryCyclePreference salaryCycle;
  final List<FixedCommitment> commitments;
  final double savingsGoalTargetAmount;
  final double monthlyPlannedSaving;
  final ReminderPreference reminder;

  int get salaryCycleStartDay => salaryCycle.monthlyStartDay;

  double get fixedCommitmentsTotal {
    return commitments.fold(0, (total, item) => total + item.amount);
  }

  SetupProfile copyWith({
    double? monthlyIncome,
    int? salaryCycleStartDay,
    SalaryCyclePreference? salaryCycle,
    List<FixedCommitment>? commitments,
    double? savingsGoalTargetAmount,
    double? monthlyPlannedSaving,
    ReminderPreference? reminder,
  }) {
    return SetupProfile(
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      salaryCycleStartDay: salaryCycleStartDay ?? this.salaryCycleStartDay,
      salaryCycle:
          salaryCycle ??
          (salaryCycleStartDay == null
              ? this.salaryCycle
              : this.salaryCycle.copyWith(
                  type: SalaryCycleType.monthly,
                  monthlyStartDay: salaryCycleStartDay,
                )),
      commitments: commitments ?? this.commitments,
      savingsGoalTargetAmount:
          savingsGoalTargetAmount ?? this.savingsGoalTargetAmount,
      monthlyPlannedSaving: monthlyPlannedSaving ?? this.monthlyPlannedSaving,
      reminder: reminder ?? this.reminder,
    );
  }
}

class FixedCommitment {
  const FixedCommitment({required this.name, required this.amount});

  final String name;
  final double amount;
}

class ReminderPreference {
  const ReminderPreference({
    required this.enabled,
    required this.minutesSinceMidnight,
  });

  final bool enabled;
  final int minutesSinceMidnight;
}
