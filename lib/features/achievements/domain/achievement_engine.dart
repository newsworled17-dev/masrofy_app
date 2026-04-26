import '../../dashboard/domain/budget_engine.dart';
import '../../expenses/domain/expense_record.dart';
import '../../onboarding/domain/salary_cycle.dart';
import '../../onboarding/domain/setup_profile.dart';
import 'achievement_models.dart';

class AchievementEngine {
  const AchievementEngine({
    BudgetEngine budgetEngine = const BudgetEngine(),
    SalaryCycleEngine salaryCycleEngine = const SalaryCycleEngine(),
  }) : _budgetEngine = budgetEngine,
       _salaryCycleEngine = salaryCycleEngine;

  final BudgetEngine _budgetEngine;
  final SalaryCycleEngine _salaryCycleEngine;

  AchievementMetrics calculate({
    required List<ExpenseRecord> expenses,
    required SetupProfile profile,
    required double monthlyPlannedSaving,
    required DateTime now,
  }) {
    final today = _dateOnly(now);
    final filteredExpenses = expenses
        .where((expense) => !_dateOnly(expense.spentAt).isAfter(today))
        .toList(growable: false)
      ..sort((left, right) => left.spentAt.compareTo(right.spentAt));
    final recordingStreak = _buildRecordingStreak(
      expenses: filteredExpenses,
      today: today,
    );

    if (filteredExpenses.isEmpty) {
      return AchievementMetrics(
        recordingStreak: recordingStreak,
        currentComplianceStreak: 0,
        longestComplianceStreak: 0,
        totalCompliantDays: 0,
        totalSavedAmount: 0,
        badges: _buildBadges(
          totalExpenses: 0,
          longestRecordingStreak: 0,
          totalSavedAmount: 0,
          hasCompliantWeek: false,
        ),
      );
    }

    final historyStart = _dateOnly(filteredExpenses.first.spentAt);
    final dailyStatuses = _buildDailyStatuses(
      expenses: filteredExpenses,
      historyStart: historyStart,
      today: today,
      profile: profile,
      monthlyPlannedSaving: monthlyPlannedSaving,
    );
    final complianceFlags = dailyStatuses
        .map((status) => status.isCompliant)
        .toList(growable: false);
    final currentComplianceStreak = _trailingTrueRun(complianceFlags);
    final longestComplianceStreak = _longestTrueRun(complianceFlags);
    final totalCompliantDays = complianceFlags.where((value) => value).length;
    final totalSavedAmount = dailyStatuses.fold<double>(
      0,
      (total, status) => total + status.savedAmount,
    );
    final bestWeek = _bestWeek(dailyStatuses);
    final hasCompliantWeek = _hasCompletedCompliantWeek(dailyStatuses);

    return AchievementMetrics(
      recordingStreak: recordingStreak,
      currentComplianceStreak: currentComplianceStreak,
      longestComplianceStreak: longestComplianceStreak,
      totalCompliantDays: totalCompliantDays,
      totalSavedAmount: totalSavedAmount,
      bestWeek: bestWeek,
      badges: _buildBadges(
        totalExpenses: filteredExpenses.length,
        longestRecordingStreak: recordingStreak.longestStreak,
        totalSavedAmount: totalSavedAmount,
        hasCompliantWeek: hasCompliantWeek,
      ),
    );
  }

  RecordingStreakSummary _buildRecordingStreak({
    required List<ExpenseRecord> expenses,
    required DateTime today,
  }) {
    final uniqueDays = expenses
        .map((expense) => _dateOnly(expense.spentAt))
        .toSet()
        .toList(growable: false)
      ..sort();
    final daySet = uniqueDays.toSet();
    var currentStreak = 0;
    var cursor = today;
    while (daySet.contains(cursor)) {
      currentStreak += 1;
      cursor = _addDays(cursor, -1);
    }

    var longestStreak = 0;
    var running = 0;
    DateTime? previous;
    for (final day in uniqueDays) {
      if (previous != null && _daysBetween(previous, day) == 1) {
        running += 1;
      } else {
        running = 1;
      }
      if (running > longestStreak) {
        longestStreak = running;
      }
      previous = day;
    }

    return RecordingStreakSummary(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      totalActiveDays: uniqueDays.length,
      totalExpenses: expenses.length,
      hasLoggedToday: daySet.contains(today),
    );
  }

  List<_DailyAchievementStatus> _buildDailyStatuses({
    required List<ExpenseRecord> expenses,
    required DateTime historyStart,
    required DateTime today,
    required SetupProfile profile,
    required double monthlyPlannedSaving,
  }) {
    final statuses = <_DailyAchievementStatus>[];
    final fixedCommitments = profile.salaryCycle.cyclePortionOfMonthly(
      profile.fixedCommitmentsTotal,
    );
    final cyclePlannedSaving = profile.salaryCycle.cyclePortionOfMonthly(
      monthlyPlannedSaving,
    );

    for (
      var date = historyStart;
      !date.isAfter(today);
      date = _addDays(date, 1)
    ) {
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
      final budget = _budgetEngine.calculate(
        monthlyIncome: profile.monthlyIncome,
        fixedCommitments: fixedCommitments,
        plannedSaving: cyclePlannedSaving,
        spentSoFar: spentSoFar,
        spentBeforeToday: spentSoFar - spentToday,
        spentToday: spentToday,
        daysRemaining: cycle.daysRemaining,
        daysInCycle: cycle.daysInCycle,
        cycleDay: cycle.cycleDay,
      );

      statuses.add(
        _DailyAchievementStatus(
          date: date,
          spentToday: spentToday,
          dailyBudget: budget.baseDailyLimit,
          isCompliant: budget.dailyAvailable >= 0,
        ),
      );
    }

    return statuses;
  }

  BestWeekSummary? _bestWeek(List<_DailyAchievementStatus> statuses) {
    if (statuses.isEmpty) {
      return null;
    }

    final today = statuses.last.date;
    final firstDate = statuses.first.date;
    var weekStart = _startOfWeek(firstDate);
    final lastWeekStart = _startOfWeek(today);
    BestWeekSummary? bestWeek;

    while (!weekStart.isAfter(lastWeekStart)) {
      final weekEndExclusive = _addDays(weekStart, 7);
      final weekStatuses = statuses.where((status) {
        return !status.date.isBefore(weekStart) &&
            status.date.isBefore(weekEndExclusive);
      }).toList(growable: false);
      if (weekStatuses.isNotEmpty) {
        final spent = weekStatuses.fold<double>(
          0,
          (total, status) => total + status.spentToday,
        );
        final budget = weekStatuses.fold<double>(
          0,
          (total, status) => total + status.dailyBudget,
        );
        final candidate = BestWeekSummary(
          start: weekStatuses.first.date,
          endInclusive: weekStatuses.last.date,
          spent: spent,
          budget: budget,
          savedAmount: budget - spent,
          isCompleteWeek: weekStatuses.length == 7,
        );

        if (bestWeek == null ||
            candidate.savedAmount > bestWeek.savedAmount ||
            (candidate.savedAmount == bestWeek.savedAmount &&
                candidate.spent < bestWeek.spent)) {
          bestWeek = candidate;
        }
      }

      weekStart = _addDays(weekStart, 7);
    }

    return bestWeek;
  }

  bool _hasCompletedCompliantWeek(List<_DailyAchievementStatus> statuses) {
    if (statuses.length < 7) {
      return false;
    }

    final today = statuses.last.date;
    final firstDate = statuses.first.date;
    var weekStart = _startOfWeek(firstDate);
    final lastWeekStart = _startOfWeek(today);

    while (!weekStart.isAfter(lastWeekStart)) {
      final weekEndExclusive = _addDays(weekStart, 7);
      final weekStatuses = statuses.where((status) {
        return !status.date.isBefore(weekStart) &&
            status.date.isBefore(weekEndExclusive);
      }).toList(growable: false);
      if (weekStatuses.length == 7 &&
          weekStatuses.every((status) => status.isCompliant)) {
        return true;
      }

      weekStart = _addDays(weekStart, 7);
    }

    return false;
  }

  List<AchievementBadge> _buildBadges({
    required int totalExpenses,
    required int longestRecordingStreak,
    required double totalSavedAmount,
    required bool hasCompliantWeek,
  }) {
    return [
      AchievementBadge(
        type: AchievementBadgeType.firstExpense,
        isUnlocked: totalExpenses >= 1,
        progress: totalExpenses.toDouble(),
        target: 1,
      ),
      AchievementBadge(
        type: AchievementBadgeType.tenExpenses,
        isUnlocked: totalExpenses >= 10,
        progress: totalExpenses.toDouble(),
        target: 10,
      ),
      AchievementBadge(
        type: AchievementBadgeType.threeDayRecordingStreak,
        isUnlocked: longestRecordingStreak >= 3,
        progress: longestRecordingStreak.toDouble(),
        target: 3,
      ),
      AchievementBadge(
        type: AchievementBadgeType.firstSevenDaysRecordingStreak,
        isUnlocked: longestRecordingStreak >= 7,
        progress: longestRecordingStreak.toDouble(),
        target: 7,
      ),
      AchievementBadge(
        type: AchievementBadgeType.firstHundredSaved,
        isUnlocked: totalSavedAmount >= 100,
        progress: totalSavedAmount,
        target: 100,
      ),
      AchievementBadge(
        type: AchievementBadgeType.weekWithoutBudgetBreak,
        isUnlocked: hasCompliantWeek,
        progress: hasCompliantWeek ? 1 : 0,
        target: 1,
      ),
    ];
  }

  int _longestTrueRun(List<bool> values) {
    var longest = 0;
    var current = 0;
    for (final value in values) {
      if (value) {
        current += 1;
        if (current > longest) {
          longest = current;
        }
      } else {
        current = 0;
      }
    }

    return longest;
  }

  int _trailingTrueRun(List<bool> values) {
    var current = 0;
    for (final value in values.reversed) {
      if (!value) {
        break;
      }
      current += 1;
    }

    return current;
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

class _DailyAchievementStatus {
  const _DailyAchievementStatus({
    required this.date,
    required this.spentToday,
    required this.dailyBudget,
    required this.isCompliant,
  });

  final DateTime date;
  final double spentToday;
  final double dailyBudget;
  final bool isCompliant;

  double get savedAmount {
    final difference = dailyBudget - spentToday;
    return difference > 0 ? difference : 0;
  }
}