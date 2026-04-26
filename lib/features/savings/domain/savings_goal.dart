class SavingsGoal {
  const SavingsGoal({
    required this.targetAmount,
    required this.currentSavedAmount,
    required this.monthlyPlannedSaving,
    required this.startDate,
    this.targetDate,
  });

  final double targetAmount;
  final double currentSavedAmount;
  final double monthlyPlannedSaving;
  final DateTime startDate;
  final DateTime? targetDate;

  bool get hasTarget => targetAmount > 0;

  SavingsGoal copyWith({
    double? targetAmount,
    double? currentSavedAmount,
    double? monthlyPlannedSaving,
    DateTime? startDate,
    DateTime? targetDate,
    bool clearTargetDate = false,
  }) {
    return SavingsGoal(
      targetAmount: targetAmount ?? this.targetAmount,
      currentSavedAmount: currentSavedAmount ?? this.currentSavedAmount,
      monthlyPlannedSaving: monthlyPlannedSaving ?? this.monthlyPlannedSaving,
      startDate: startDate ?? this.startDate,
      targetDate: clearTargetDate ? null : targetDate ?? this.targetDate,
    );
  }
}
