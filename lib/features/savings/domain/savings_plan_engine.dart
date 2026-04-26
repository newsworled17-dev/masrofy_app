import 'dart:math' as math;

import 'savings_goal.dart';

enum SavingsGoalStatus { excellent, needsAttention, unrealistic }

class SavingsGoalSummary {
  const SavingsGoalSummary({
    required this.progress,
    required this.remainingAmount,
    required this.forecastDate,
    required this.monthlyGap,
    required this.dailyBudgetImpact,
    required this.status,
  });

  final double progress;
  final double remainingAmount;
  final DateTime? forecastDate;
  final double monthlyGap;
  final double dailyBudgetImpact;
  final SavingsGoalStatus status;

  String get statusLabel {
    return switch (status) {
      SavingsGoalStatus.excellent => 'ممتاز',
      SavingsGoalStatus.needsAttention => 'محتاج متابعة',
      SavingsGoalStatus.unrealistic => 'غير واقعي حاليًا',
    };
  }
}

class SavingsPlanEngine {
  const SavingsPlanEngine();

  SavingsGoalSummary calculate({
    required SavingsGoal goal,
    required double monthlyIncome,
    required double fixedCommitments,
    required double spentSoFar,
    required int daysRemaining,
    required DateTime now,
  }) {
    final safeTarget = math.max(0, goal.targetAmount).toDouble();
    final safeCurrent = math
        .min(math.max(0, goal.currentSavedAmount), safeTarget)
        .toDouble();
    final safeMonthlySaving = math.max(0, goal.monthlyPlannedSaving).toDouble();
    final remainingAmount = math.max(0, safeTarget - safeCurrent).toDouble();
    final progress = safeTarget <= 0
        ? 0.0
        : (safeCurrent / safeTarget).clamp(0.0, 1.0).toDouble();
    final safeDaysRemaining = math.max(1, daysRemaining);
    final dailyBudgetImpact = safeMonthlySaving / safeDaysRemaining;
    final forecastDate = _forecastDate(
      now: now,
      remainingAmount: remainingAmount,
      monthlyPlannedSaving: safeMonthlySaving,
    );
    final monthlyGap = _monthlyGap(
      now: now,
      targetDate: goal.targetDate,
      remainingAmount: remainingAmount,
      monthlyPlannedSaving: safeMonthlySaving,
    );
    final spendableAfterPlan =
        monthlyIncome - fixedCommitments - spentSoFar - safeMonthlySaving;

    return SavingsGoalSummary(
      progress: progress,
      remainingAmount: remainingAmount,
      forecastDate: forecastDate,
      monthlyGap: monthlyGap,
      dailyBudgetImpact: dailyBudgetImpact,
      status: _status(
        spendableAfterPlan: spendableAfterPlan,
        monthlyGap: monthlyGap,
        remainingAmount: remainingAmount,
      ),
    );
  }

  DateTime? _forecastDate({
    required DateTime now,
    required double remainingAmount,
    required double monthlyPlannedSaving,
  }) {
    if (remainingAmount <= 0) {
      return DateTime(now.year, now.month, now.day);
    }
    if (monthlyPlannedSaving <= 0) {
      return null;
    }

    final months = (remainingAmount / monthlyPlannedSaving).ceil();
    return DateTime(now.year, now.month + months, now.day);
  }

  double _monthlyGap({
    required DateTime now,
    required DateTime? targetDate,
    required double remainingAmount,
    required double monthlyPlannedSaving,
  }) {
    if (targetDate == null || remainingAmount <= 0) {
      return 0;
    }

    final monthsLeft = math.max(
      1,
      (targetDate.year - now.year) * 12 + targetDate.month - now.month,
    );
    final requiredMonthly = remainingAmount / monthsLeft;
    return math.max(0, requiredMonthly - monthlyPlannedSaving).toDouble();
  }

  SavingsGoalStatus _status({
    required double spendableAfterPlan,
    required double monthlyGap,
    required double remainingAmount,
  }) {
    if (remainingAmount <= 0) {
      return SavingsGoalStatus.excellent;
    }
    if (spendableAfterPlan <= 0) {
      return SavingsGoalStatus.unrealistic;
    }
    if (monthlyGap > 0) {
      return SavingsGoalStatus.needsAttention;
    }
    return SavingsGoalStatus.excellent;
  }
}
