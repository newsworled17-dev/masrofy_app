enum ExpenseTone { neutral, warning, success }

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.userName,
    required this.monthLabel,
    required this.monthlyIncome,
    required this.fixedCommitments,
    required this.plannedSaving,
    required this.spentSoFar,
    this.spentBeforeToday = 0,
    this.spentToday = 0,
    required this.daysRemaining,
    required this.daysInCycle,
    required this.cycleDay,
    required this.savingsGoal,
    required this.advice,
    required this.recentExpenses,
  });

  final String userName;
  final String monthLabel;
  final double monthlyIncome;
  final double fixedCommitments;
  final double plannedSaving;
  final double spentSoFar;
  final double spentBeforeToday;
  final double spentToday;
  final int daysRemaining;
  final int daysInCycle;
  final int cycleDay;
  final SavingsGoalPreview savingsGoal;
  final AdvicePreview advice;
  final List<ExpensePreview> recentExpenses;

  DashboardSnapshot copyWith({
    String? userName,
    String? monthLabel,
    double? monthlyIncome,
    double? fixedCommitments,
    double? plannedSaving,
    double? spentSoFar,
    double? spentBeforeToday,
    double? spentToday,
    int? daysRemaining,
    int? daysInCycle,
    int? cycleDay,
    SavingsGoalPreview? savingsGoal,
    AdvicePreview? advice,
    List<ExpensePreview>? recentExpenses,
  }) {
    return DashboardSnapshot(
      userName: userName ?? this.userName,
      monthLabel: monthLabel ?? this.monthLabel,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      fixedCommitments: fixedCommitments ?? this.fixedCommitments,
      plannedSaving: plannedSaving ?? this.plannedSaving,
      spentSoFar: spentSoFar ?? this.spentSoFar,
      spentBeforeToday: spentBeforeToday ?? this.spentBeforeToday,
      spentToday: spentToday ?? this.spentToday,
      daysRemaining: daysRemaining ?? this.daysRemaining,
      daysInCycle: daysInCycle ?? this.daysInCycle,
      cycleDay: cycleDay ?? this.cycleDay,
      savingsGoal: savingsGoal ?? this.savingsGoal,
      advice: advice ?? this.advice,
      recentExpenses: recentExpenses ?? this.recentExpenses,
    );
  }
}

class BudgetSummary {
  const BudgetSummary({
    required this.monthlySpendable,
    required this.monthlyRemaining,
    required this.dailyAvailable,
    required this.spendProgress,
    required this.cycleProgress,
    required this.statusLabel,
    this.baseDailyLimit = 0,
    this.accruedAvailable = 0,
    this.carryoverBalance = 0,
    this.openingBalance = 0,
    this.spentBeforeToday = 0,
    this.spentToday = 0,
  });

  final double monthlySpendable;
  final double monthlyRemaining;
  final double dailyAvailable;
  final double spendProgress;
  final double cycleProgress;
  final String statusLabel;
  final double baseDailyLimit;
  final double accruedAvailable;
  final double carryoverBalance;
  final double openingBalance;
  final double spentBeforeToday;
  final double spentToday;

  double get savedFromPreviousDays {
    return carryoverBalance > 0 ? carryoverBalance : 0;
  }

  double get deficitFromPreviousDays {
    return carryoverBalance < 0 ? -carryoverBalance : 0;
  }

  double get currentDeficit {
    return dailyAvailable < 0 ? -dailyAvailable : 0;
  }

  bool get hasSavedBalance {
    return savedFromPreviousDays > 0;
  }

  bool get isCurrentlyNegative {
    return dailyAvailable < 0;
  }
}

class SavingsGoalPreview {
  const SavingsGoalPreview({
    required this.title,
    required this.currentAmount,
    required this.targetAmount,
    required this.nextStep,
  });

  final String title;
  final double currentAmount;
  final double targetAmount;
  final String nextStep;

  double get progress {
    if (targetAmount <= 0) {
      return 0;
    }

    return (currentAmount / targetAmount).clamp(0.0, 1.0).toDouble();
  }
}

class AdvicePreview {
  const AdvicePreview({
    required this.eyebrow,
    required this.title,
    required this.reason,
  });

  final String eyebrow;
  final String title;
  final String reason;
}

class ExpensePreview {
  const ExpensePreview({
    required this.title,
    required this.meta,
    required this.amount,
    required this.status,
    this.tone = ExpenseTone.neutral,
  });

  final String title;
  final String meta;
  final double amount;
  final String status;
  final ExpenseTone tone;
}
