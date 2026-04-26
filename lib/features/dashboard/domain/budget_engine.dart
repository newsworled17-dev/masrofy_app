import 'dart:math' as math;

import 'dashboard_models.dart';

class BudgetEngine {
  const BudgetEngine();

  BudgetSummary calculate({
    required double monthlyIncome,
    required double fixedCommitments,
    required double plannedSaving,
    required double spentSoFar,
    required int daysRemaining,
    required int daysInCycle,
    required int cycleDay,
    double openingBalance = 0,
    double? spentBeforeToday,
    double? spentToday,
  }) {
    final monthlySpendable = math
        .max(0, monthlyIncome - fixedCommitments - plannedSaving)
        .toDouble();
    final safeCycleDays = math.max(1, daysInCycle);
    final safeCycleDay = cycleDay.clamp(1, safeCycleDays);
    final normalizedSpentToday = (spentToday ?? 0).toDouble();
    final normalizedSpentBeforeToday =
        spentBeforeToday?.toDouble() ?? (spentSoFar - normalizedSpentToday);
    final accruedBeforeToday = openingBalance +
        ((safeCycleDay - 1) * (monthlySpendable / safeCycleDays));
    final baseDailyLimit = monthlySpendable / safeCycleDays;
    final accruedAvailable = openingBalance + (baseDailyLimit * safeCycleDay);
    final carryoverBalance = accruedBeforeToday - normalizedSpentBeforeToday;
    final dailyAvailable = accruedAvailable - spentSoFar;
    final monthlyRemaining =
        (openingBalance + monthlySpendable - spentSoFar).toDouble();
    final spendCapacity = monthlySpendable + math.max(0, openingBalance);
    final spendProgress = spendCapacity <= 0
        ? 0.0
        : (spentSoFar / spendCapacity).clamp(0.0, 1.0).toDouble();
    final cycleProgress = daysInCycle <= 0
        ? 0.0
        : (safeCycleDay / safeCycleDays).clamp(0.0, 1.0).toDouble();

    return BudgetSummary(
      monthlySpendable: monthlySpendable,
      monthlyRemaining: monthlyRemaining,
      dailyAvailable: dailyAvailable,
      spendProgress: spendProgress,
      cycleProgress: cycleProgress,
      statusLabel: _statusLabel(
        dailyAvailable: dailyAvailable,
        carryoverBalance: carryoverBalance,
        monthlyRemaining: monthlyRemaining,
        baseDailyLimit: baseDailyLimit,
      ),
      baseDailyLimit: baseDailyLimit,
      accruedAvailable: accruedAvailable,
      carryoverBalance: carryoverBalance,
      openingBalance: openingBalance,
      spentBeforeToday: normalizedSpentBeforeToday,
      spentToday: normalizedSpentToday,
    );
  }

  String _statusLabel({
    required double dailyAvailable,
    required double carryoverBalance,
    required double monthlyRemaining,
    required double baseDailyLimit,
  }) {
    if (dailyAvailable < 0) {
      return 'أنت داخل عجز';
    }

    if (carryoverBalance > baseDailyLimit && baseDailyLimit > 0) {
      return 'عندك موفر من الأيام اللي فاتت';
    }

    if (monthlyRemaining <= 0) {
      return 'تحتاج تهدئة الصرف';
    }

    if (dailyAvailable < math.max(180, baseDailyLimit * 0.5)) {
      return 'راقب الصرف اليوم';
    }

    return 'ضمن الخطة';
  }
}
