import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../dashboard/domain/budget_engine.dart';
import '../../../dashboard/domain/dashboard_models.dart';
import '../../../expenses/domain/expense_record.dart';
import '../../../expenses/presentation/providers/expense_providers.dart';
import '../../../onboarding/domain/setup_profile.dart';
import '../../../onboarding/presentation/providers/setup_providers.dart';
import '../../../savings/domain/savings_goal.dart';
import '../../../savings/presentation/providers/savings_providers.dart';
import '../../domain/insights_engine.dart';
import '../../domain/insights_models.dart';

final insightsEngineProvider = Provider<InsightsEngine>((ref) {
  return const InsightsEngine();
});

final insightsSnapshotProvider = Provider<InsightsSnapshot?>((ref) {
  final profile = ref.watch(setupProfileProvider).whenOrNull(data: (p) => p);
  if (profile == null) {
    return null;
  }

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final cycle = ref
      .watch(salaryCycleEngineProvider)
      .currentCycle(now: now, preference: profile.salaryCycle);
  final previousWeekStart = _startOfWeek(today).subtract(const Duration(days: 7));
  final previousMonthStart = DateTime(today.year, today.month - 1, 1);
  final analysisStart = _earliestDate([
    cycle.start,
    previousWeekStart,
    previousMonthStart,
  ]);
  final analysisEnd = _latestDate([
    cycle.end,
    today.add(const Duration(days: 1)),
  ]);
  final expenses =
      ref
          .watch(
            expensesForCycleProvider((
              start: analysisStart,
              end: analysisEnd,
            )),
          )
          .whenOrNull(data: (items) => items) ??
      const <ExpenseRecord>[];
  final savingsGoal = ref.watch(savingsGoalProvider);
  final spentSoFar = expenses.fold(0.0, (total, item) => total + item.amount);
  final spentToday = expenses
      .where((item) => _isSameDay(item.spentAt, now))
      .fold(0.0, (total, item) => total + item.amount);
  final plannedSaving = _plannedSaving(profile, savingsGoal);
  final cycleCommitments = profile.salaryCycle.cyclePortionOfMonthly(
    profile.fixedCommitmentsTotal,
  );
  final cyclePlannedSaving = profile.salaryCycle.cyclePortionOfMonthly(
    plannedSaving,
  );
  final budget = const BudgetEngine().calculate(
    monthlyIncome: profile.monthlyIncome,
    fixedCommitments: cycleCommitments,
    plannedSaving: cyclePlannedSaving,
    spentSoFar: spentSoFar,
    spentBeforeToday: spentSoFar - spentToday,
    spentToday: spentToday,
    daysRemaining: cycle.daysRemaining,
    daysInCycle: cycle.daysInCycle,
    cycleDay: cycle.cycleDay,
  );

  return ref
      .watch(insightsEngineProvider)
      .calculate(
        expenses: expenses,
        budget: budget,
        now: now,
        cycleDay: cycle.cycleDay,
        daysInCycle: cycle.daysInCycle,
        cycleStart: cycle.start,
        cycleEnd: cycle.end,
      );
});

final homeAdviceProvider = Provider<AdvicePreview>((ref) {
  final primaryInsight = ref.watch(insightsSnapshotProvider)?.primaryInsight;
  if (primaryInsight == null) {
    return const AdvicePreview(
      eyebrow: 'نصيحة اليوم',
      title: 'سجل أول مصروف',
      reason: 'كل مصروف هيساعد ميزانية اليوم تبقى أدق.',
    );
  }

  return AdvicePreview(
    eyebrow: primaryInsight.type == InsightType.warning
        ? 'تنبيه اليوم'
        : 'نصيحة اليوم',
    title: primaryInsight.title,
    reason: primaryInsight.reason,
  );
});

double _plannedSaving(SetupProfile profile, SavingsGoal? savingsGoal) {
  return savingsGoal?.monthlyPlannedSaving ??
      (profile.monthlyPlannedSaving > 0
          ? profile.monthlyPlannedSaving
          : profile.savingsGoalTargetAmount);
}

bool _isSameDay(DateTime value, DateTime other) {
  return value.year == other.year &&
      value.month == other.month &&
      value.day == other.day;
}

DateTime _startOfWeek(DateTime date) {
  final offset = (date.weekday + 1) % 7;
  return DateTime(date.year, date.month, date.day - offset);
}

DateTime _earliestDate(List<DateTime> dates) {
  return dates.reduce((left, right) => left.isBefore(right) ? left : right);
}

DateTime _latestDate(List<DateTime> dates) {
  return dates.reduce((left, right) => left.isAfter(right) ? left : right);
}
