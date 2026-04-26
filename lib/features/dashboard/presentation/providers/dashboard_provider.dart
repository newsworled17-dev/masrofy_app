import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../expenses/domain/expense_draft.dart';
import '../../../expenses/domain/expense_record.dart';
import '../../../expenses/presentation/providers/expense_providers.dart';
import '../../../insights/presentation/providers/insights_providers.dart';
import '../../../onboarding/domain/setup_profile.dart';
import '../../../onboarding/domain/salary_cycle.dart';
import '../../../onboarding/presentation/providers/setup_providers.dart';
import '../../../savings/domain/savings_goal.dart';
import '../../../savings/presentation/providers/savings_providers.dart';
import '../../domain/budget_engine.dart';
import '../../domain/dashboard_models.dart';

final dashboardControllerProvider =
    NotifierProvider<DashboardController, DashboardSnapshot?>(
      DashboardController.new,
    );

final dashboardSnapshotProvider = Provider<DashboardSnapshot?>((ref) {
  return ref.watch(dashboardControllerProvider);
});

final budgetEngineProvider = Provider<BudgetEngine>((ref) {
  return const BudgetEngine();
});

final dashboardBudgetSummaryProvider = Provider<BudgetSummary?>((ref) {
  final snapshot = ref.watch(dashboardSnapshotProvider);
  if (snapshot == null) {
    return null;
  }

  return ref
      .watch(budgetEngineProvider)
      .calculate(
        monthlyIncome: snapshot.monthlyIncome,
        fixedCommitments: snapshot.fixedCommitments,
        plannedSaving: snapshot.plannedSaving,
        spentSoFar: snapshot.spentSoFar,
        spentBeforeToday: snapshot.spentBeforeToday,
        spentToday: snapshot.spentToday,
        daysRemaining: snapshot.daysRemaining,
        daysInCycle: snapshot.daysInCycle,
        cycleDay: snapshot.cycleDay,
      );
});

class DashboardController extends Notifier<DashboardSnapshot?> {
  @override
  DashboardSnapshot? build() {
    final setupProfile = ref
        .watch(setupProfileProvider)
        .whenOrNull(data: (profile) => profile);
    if (setupProfile == null) {
      return null;
    }

    final now = DateTime.now();
    final cycle = ref
        .watch(salaryCycleEngineProvider)
        .currentCycle(now: now, preference: setupProfile.salaryCycle);
    final expenses =
        ref
            .watch(
              expensesForCycleProvider((start: cycle.start, end: cycle.end)),
            )
            .whenOrNull(data: (items) => items) ??
        const <ExpenseRecord>[];
    final savingsGoal = ref.watch(savingsGoalProvider);
    final advice = ref.watch(homeAdviceProvider);

    return _snapshotFromSetup(
      setupProfile,
      now,
      cycle,
      expenses,
      savingsGoal,
      advice,
    );
  }

  Future<bool> addExpense(ExpenseDraft draft) async {
    if (state == null || !draft.isReadyToSave) {
      return false;
    }

    return ref.read(expenseRepositoryProvider).saveExpense(draft);
  }
}

DashboardSnapshot _snapshotFromSetup(
  SetupProfile profile,
  DateTime now,
  SalaryCycle cycle,
  List<ExpenseRecord> expenses,
  SavingsGoal? savingsGoal,
  AdvicePreview advice,
) {
  final monthlyPlannedSaving =
      savingsGoal?.monthlyPlannedSaving ??
      (profile.monthlyPlannedSaving > 0
          ? profile.monthlyPlannedSaving
          : profile.savingsGoalTargetAmount);
  final cycleCommitments = profile.salaryCycle.cyclePortionOfMonthly(
    profile.fixedCommitmentsTotal,
  );
  final cyclePlannedSaving = profile.salaryCycle.cyclePortionOfMonthly(
    monthlyPlannedSaving,
  );
  final spentSoFar = expenses.fold(0.0, (total, item) => total + item.amount);
  final spentToday = expenses
      .where((item) => _isSameDay(item.spentAt, now))
      .fold(0.0, (total, item) => total + item.amount);
  final spentBeforeToday = spentSoFar - spentToday;
  final savingsTarget =
      savingsGoal?.targetAmount ?? profile.savingsGoalTargetAmount;
  final savingsCurrent = savingsGoal?.currentSavedAmount ?? 0;

  return DashboardSnapshot(
    userName: 'صاحب الخطة',
    monthLabel: _arabicMonthLabel(now),
    monthlyIncome: profile.monthlyIncome,
    fixedCommitments: cycleCommitments,
    plannedSaving: cyclePlannedSaving,
    spentSoFar: spentSoFar,
    spentBeforeToday: spentBeforeToday,
    spentToday: spentToday,
    daysRemaining: cycle.daysRemaining,
    daysInCycle: cycle.daysInCycle,
    cycleDay: cycle.cycleDay,
    savingsGoal: SavingsGoalPreview(
      title: savingsTarget > 0 ? 'هدف التوفير' : 'حدد هدف التوفير',
      currentAmount: savingsCurrent,
      targetAmount: savingsTarget,
      nextStep: savingsTarget > 0
          ? 'الخطة مبنية على توفير ${_formatAmount(monthlyPlannedSaving)} جنيه شهريًا.'
          : 'أضف هدفًا بسيطًا عشان ميزانية اليوم تبقى أدق.',
    ),
    advice: advice,
    recentExpenses: expenses
        .take(5)
        .map(_expensePreviewFromRecord)
        .toList(growable: false),
  );
}

String _arabicMonthLabel(DateTime date) {
  const months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  return '${months[date.month - 1]} ${date.year}';
}

String _formatAmount(double amount) {
  final value = amount.round().toString();
  return value.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
}

ExpensePreview _expensePreviewFromRecord(ExpenseRecord record) {
  return ExpensePreview(
    title: record.category,
    meta: _formatExpenseMeta(record.spentAt),
    amount: record.amount,
    status: record.description.trim().isEmpty
        ? record.sourceLabel
        : record.description.trim(),
    tone: _toneForCategory(record.category),
  );
}

ExpenseTone _toneForCategory(String category) {
  return switch (category) {
    ExpenseCategories.grocery ||
    ExpenseCategories.health => ExpenseTone.success,
    ExpenseCategories.coffee ||
    ExpenseCategories.entertainment => ExpenseTone.warning,
    _ => ExpenseTone.neutral,
  };
}

bool _isSameDay(DateTime value, DateTime other) {
  return value.year == other.year &&
      value.month == other.month &&
      value.day == other.day;
}

String _formatExpenseMeta(DateTime spentAt) {
  final now = DateTime.now();
  final date = DateTime(spentAt.year, spentAt.month, spentAt.day);
  final today = DateTime(now.year, now.month, now.day);
  final label = date == today
      ? 'اليوم'
      : date == today.subtract(const Duration(days: 1))
      ? 'أمس'
      : '${spentAt.day}/${spentAt.month}';
  final hour = spentAt.hour.toString().padLeft(2, '0');
  final minute = spentAt.minute.toString().padLeft(2, '0');

  return '$label، $hour:$minute';
}
