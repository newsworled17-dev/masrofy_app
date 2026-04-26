import 'dart:math' as math;

import '../../achievements/domain/achievement_models.dart';
import '../../dashboard/domain/budget_engine.dart';
import '../../dashboard/domain/dashboard_models.dart';
import '../../expenses/domain/expense_record.dart';
import '../../onboarding/domain/salary_cycle.dart';
import '../../onboarding/domain/setup_profile.dart';
import 'challenge_models.dart';

class ChallengeEngine {
  const ChallengeEngine({
    BudgetEngine budgetEngine = const BudgetEngine(),
    SalaryCycleEngine salaryCycleEngine = const SalaryCycleEngine(),
  }) : _budgetEngine = budgetEngine,
       _salaryCycleEngine = salaryCycleEngine;

  final BudgetEngine _budgetEngine;
  final SalaryCycleEngine _salaryCycleEngine;

  ChallengesSnapshot calculate({
    required List<ExpenseRecord> expenses,
    required SetupProfile profile,
    required double monthlyPlannedSaving,
    required AchievementMetrics achievements,
    required DateTime now,
  }) {
    final today = _dateOnly(now);
    final filteredExpenses = expenses
        .where((expense) => !_dateOnly(expense.spentAt).isAfter(today))
        .toList(growable: false)
      ..sort((left, right) => left.spentAt.compareTo(right.spentAt));
    final trackingStart = filteredExpenses.isEmpty
        ? today
        : _dateOnly(filteredExpenses.first.spentAt);

    final sevenDay = _buildSevenDayChallenge(achievements.currentComplianceStreak);
    final saveThisWeek = _buildSaveThisWeekChallenge(
      expenses: filteredExpenses,
      profile: profile,
      monthlyPlannedSaving: monthlyPlannedSaving,
      today: today,
      trackingStart: trackingStart,
    );
    final reduceCategory = _buildReduceCategoryChallenge(
      expenses: filteredExpenses,
      today: today,
      trackingStart: trackingStart,
    );
    final challenges = [sevenDay, saveThisWeek, reduceCategory];

    return ChallengesSnapshot(
      challenges: challenges,
      currentChallenge: _selectCurrentChallenge(challenges),
    );
  }

  ChallengeSnapshot _buildSevenDayChallenge(int currentComplianceStreak) {
    final progressDays = math.min(currentComplianceStreak, 7);
    final isCompleted = progressDays >= 7;
    return ChallengeSnapshot(
      type: ChallengeType.sevenDayCommitment,
      title: 'تحدي 7 أيام التزام',
      progressLabel: 'اليوم $progressDays من 7',
      message: isCompleted
          ? 'كسبت التحدي، حافظ على نفس الهدوء في الأيام الجاية.'
          : 'كمل، باقي ${7 - progressDays} أيام وتكسب التحدي.',
      status: isCompleted ? ChallengeStatus.completed : ChallengeStatus.active,
      progressRatio: progressDays / 7,
      currentValue: progressDays.toDouble(),
      targetValue: 7,
    );
  }

  ChallengeSnapshot _buildSaveThisWeekChallenge({
    required List<ExpenseRecord> expenses,
    required SetupProfile profile,
    required double monthlyPlannedSaving,
    required DateTime today,
    required DateTime trackingStart,
  }) {
    const targetAmount = 300.0;
    final weekStart = _startOfWeek(today);
    final effectiveStart = weekStart.isBefore(trackingStart)
        ? trackingStart
        : weekStart;
    final rangeEnd = _addDays(today, 1);
    final weekSpent = expenses
        .where(
          (expense) =>
              !_dateOnly(expense.spentAt).isBefore(effectiveStart) &&
              expense.spentAt.isBefore(rangeEnd),
        )
        .fold<double>(0, (total, expense) => total + expense.amount);
    final weekBudget = _budgetForRange(
      start: effectiveStart,
      endExclusive: rangeEnd,
      expenses: expenses,
      profile: profile,
      monthlyPlannedSaving: monthlyPlannedSaving,
    );
    final saved = math.max(0, weekBudget - weekSpent).toDouble();
    final progress = (saved / targetAmount).clamp(0.0, 1.0).toDouble();
    final isCompleted = saved >= targetAmount;

    return ChallengeSnapshot(
      type: ChallengeType.saveAmountThisWeek,
      title: 'وفر 300 جنيه هذا الأسبوع',
      progressLabel:
          'وفرت ${_formatAmount(saved)} من ${_formatAmount(targetAmount)}',
      message: isCompleted
          ? 'وصلت للهدف الأسبوعي، كمّل بنفس الهدوء.'
          : 'باقي ${_formatAmount(targetAmount - saved)} جنيه وتكمل التحدي.',
      status: isCompleted ? ChallengeStatus.completed : ChallengeStatus.active,
      progressRatio: progress,
      currentValue: saved,
      targetValue: targetAmount,
    );
  }

  ChallengeSnapshot _buildReduceCategoryChallenge({
    required List<ExpenseRecord> expenses,
    required DateTime today,
    required DateTime trackingStart,
  }) {
    final currentWeekStart = _startOfWeek(today);
    final previousWeekStart = _addDays(currentWeekStart, -7);
    if (previousWeekStart.isBefore(_startOfWeek(trackingStart))) {
      return const ChallengeSnapshot(
        type: ChallengeType.reduceTopCategory,
        title: 'قلل أعلى فئة 15%',
        progressLabel: 'لسه محتاجة أسبوع بيانات كامل',
        message: 'التحدي الذكي سيتفعّل بعد ما يبقى عندك أسبوع سابق نقدر نقارن به.',
        status: ChallengeStatus.locked,
        progressRatio: 0,
      );
    }

    final previousWeekEnd = currentWeekStart;
    final currentWeekEnd = _addDays(today, 1);
    final previousWeekExpenses = _expensesInRange(
      expenses,
      previousWeekStart,
      previousWeekEnd,
    );
    if (previousWeekExpenses.isEmpty) {
      return const ChallengeSnapshot(
        type: ChallengeType.reduceTopCategory,
        title: 'قلل أعلى فئة 15%',
        progressLabel: 'مفيش بيانات كفاية للأسبوع السابق',
        message: 'سجّل مصروفات أكتر هذا الأسبوع علشان التحدي الذكي يشتغل الأسبوع الجاي.',
        status: ChallengeStatus.locked,
        progressRatio: 0,
      );
    }

    final previousSummary = _topCategorySummary(previousWeekExpenses);
    if (previousSummary == null) {
      return const ChallengeSnapshot(
        type: ChallengeType.reduceTopCategory,
        title: 'قلل أعلى فئة 15%',
        progressLabel: 'لسه مش واضح أعلى بند',
        message: 'سجّل مصروفات أكتر بفئات واضحة علشان نطلع لك تحدي تقليل مناسب.',
        status: ChallengeStatus.locked,
        progressRatio: 0,
      );
    }

    final targetAmount = previousSummary.total * 0.85;
    final currentSpend = _expensesInRange(expenses, currentWeekStart, currentWeekEnd)
        .where((expense) => expense.category == previousSummary.category)
        .fold<double>(0, (total, expense) => total + expense.amount);
    final currentWeekDays = _daysBetween(currentWeekStart, currentWeekEnd);
    final expectedSpendToDate = targetAmount * (currentWeekDays / 7);
    final progress = _categoryChallengeProgress(
      currentSpend: currentSpend,
      expectedSpendToDate: expectedSpendToDate,
      elapsedDays: currentWeekDays,
    );
    final isCompleted = currentWeekDays >= 7 && currentSpend <= targetAmount;
    final message = currentSpend <= expectedSpendToDate
        ? 'ماشي كويس، صرف ${previousSummary.category} أقل من السقف المستهدف لحد دلوقتي.'
        : 'خفف ${previousSummary.category} شوية علشان ترجع داخل السقف المستهدف.';

    return ChallengeSnapshot(
      type: ChallengeType.reduceTopCategory,
      title: 'قلل ${previousSummary.category} 15%',
      progressLabel:
          'صرفت ${_formatAmount(currentSpend)} من حد ${_formatAmount(targetAmount)}',
      message: isCompleted
          ? 'تمام، خلصت التحدي من غير ما تكسر سقف ${previousSummary.category}.'
          : message,
      status: isCompleted ? ChallengeStatus.completed : ChallengeStatus.active,
      progressRatio: progress,
      currentValue: currentSpend,
      targetValue: targetAmount,
      categoryName: previousSummary.category,
    );
  }

  ChallengeSnapshot _selectCurrentChallenge(List<ChallengeSnapshot> challenges) {
    final unlockedActive = challenges
        .where((challenge) => !challenge.isLocked && !challenge.isCompleted)
        .toList(growable: false);
    final candidates = unlockedActive.isNotEmpty
        ? unlockedActive
        : challenges
              .where((challenge) => !challenge.isLocked)
              .toList(growable: false);
    if (candidates.isEmpty) {
      return challenges.first;
    }

    candidates.sort((left, right) {
      final progressComparison = right.progressRatio.compareTo(left.progressRatio);
      if (progressComparison != 0) {
        return progressComparison;
      }

      return _challengePriority(left.type).compareTo(
        _challengePriority(right.type),
      );
    });

    return candidates.first;
  }

  int _challengePriority(ChallengeType type) {
    return switch (type) {
      ChallengeType.sevenDayCommitment => 0,
      ChallengeType.saveAmountThisWeek => 1,
      ChallengeType.reduceTopCategory => 2,
    };
  }

  double _budgetForRange({
    required DateTime start,
    required DateTime endExclusive,
    required List<ExpenseRecord> expenses,
    required SetupProfile profile,
    required double monthlyPlannedSaving,
  }) {
    var totalBudget = 0.0;
    for (
      var date = start;
      date.isBefore(endExclusive);
      date = _addDays(date, 1)
    ) {
      totalBudget += _budgetForDate(
        date: date,
        expenses: expenses,
        profile: profile,
        monthlyPlannedSaving: monthlyPlannedSaving,
      ).baseDailyLimit;
    }

    return totalBudget;
  }

  _CategorySummary? _topCategorySummary(List<ExpenseRecord> expenses) {
    if (expenses.isEmpty) {
      return null;
    }

    final totals = <String, double>{};
    final counts = <String, int>{};
    var totalSpent = 0.0;
    for (final expense in expenses) {
      totals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
      counts.update(expense.category, (value) => value + 1, ifAbsent: () => 1);
      totalSpent += expense.amount;
    }

    final top = totals.entries.reduce(
      (left, right) => left.value >= right.value ? left : right,
    );
    final count = counts[top.key] ?? 0;
    final percent = totalSpent <= 0 ? 0.0 : top.value / totalSpent;
    if (count < 2 && percent < 0.15) {
      return null;
    }

    return _CategorySummary(
      category: top.key,
      total: top.value,
      count: count,
    );
  }

  List<ExpenseRecord> _expensesInRange(
    List<ExpenseRecord> expenses,
    DateTime start,
    DateTime endExclusive,
  ) {
    return expenses.where((expense) {
      final date = _dateOnly(expense.spentAt);
      return !date.isBefore(start) && date.isBefore(endExclusive);
    }).toList(growable: false);
  }

  double _categoryChallengeProgress({
    required double currentSpend,
    required double expectedSpendToDate,
    required int elapsedDays,
  }) {
    final dayProgress = (elapsedDays / 7).clamp(0.0, 1.0).toDouble();
    if (expectedSpendToDate <= 0 || currentSpend <= expectedSpendToDate) {
      return dayProgress;
    }

    return (dayProgress * (expectedSpendToDate / currentSpend).clamp(0.0, 1.0))
        .clamp(0.0, 1.0)
        .toDouble();
  }

  BudgetSummary _budgetForDate({
    required DateTime date,
    required List<ExpenseRecord> expenses,
    required SetupProfile profile,
    required double monthlyPlannedSaving,
  }) {
    final cycle = _salaryCycleEngine.currentCycle(
      now: date,
      preference: profile.salaryCycle,
    );
    final cycleStart = _dateOnly(cycle.start);
    final dayEndExclusive = _addDays(date, 1);
    final cycleExpenses = expenses.where((expense) {
      final spentAt = expense.spentAt;
      return !spentAt.isBefore(cycleStart) && spentAt.isBefore(dayEndExclusive);
    }).toList(growable: false);
    final spentSoFar = cycleExpenses.fold<double>(
      0,
      (total, item) => total + item.amount,
    );
    final spentToday = cycleExpenses
        .where((expense) => _dateOnly(expense.spentAt) == date)
        .fold<double>(0, (total, item) => total + item.amount);

    return _budgetEngine.calculate(
      monthlyIncome: profile.monthlyIncome,
      fixedCommitments: profile.salaryCycle.cyclePortionOfMonthly(
        profile.fixedCommitmentsTotal,
      ),
      plannedSaving: profile.salaryCycle.cyclePortionOfMonthly(
        monthlyPlannedSaving,
      ),
      spentSoFar: spentSoFar,
      spentBeforeToday: spentSoFar - spentToday,
      spentToday: spentToday,
      daysRemaining: cycle.daysRemaining,
      daysInCycle: cycle.daysInCycle,
      cycleDay: cycle.cycleDay,
    );
  }

  String _formatAmount(double amount) {
    final value = amount.round().toString();
    return value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  DateTime _addDays(DateTime value, int days) {
    return DateTime(value.year, value.month, value.day + days);
  }

  int _daysBetween(DateTime start, DateTime end) {
    final startUtc = DateTime.utc(start.year, start.month, start.day);
    final endUtc = DateTime.utc(end.year, end.month, end.day);
    return endUtc.difference(startUtc).inDays;
  }

  DateTime _startOfWeek(DateTime date) {
    final offset = (date.weekday + 1) % 7;
    return _addDays(date, -offset);
  }
}

class _CategorySummary {
  const _CategorySummary({
    required this.category,
    required this.total,
    required this.count,
  });

  final String category;
  final double total;
  final int count;
}
