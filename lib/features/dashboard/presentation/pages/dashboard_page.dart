import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/ui/ui.dart';
import '../../../expenses/domain/expense_draft.dart';
import '../../../expenses/presentation/providers/expense_providers.dart';
import '../../../expenses/presentation/widgets/expense_capture_sheet.dart';
import '../../../onboarding/presentation/providers/setup_providers.dart';
import '../../../savings/domain/savings_goal.dart';
import '../../../savings/domain/savings_plan_engine.dart';
import '../../../savings/presentation/providers/savings_providers.dart';
import '../../../achievements/domain/achievement_models.dart';
import '../../../achievements/presentation/providers/achievement_providers.dart';
import '../../../challenges/domain/challenge_models.dart';
import '../../../challenges/presentation/providers/challenge_providers.dart';
import '../../../challenges/presentation/widgets/challenges_panel.dart';
import '../../domain/dashboard_models.dart';
import '../providers/dashboard_provider.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(dashboardSnapshotProvider);
    final budget = ref.watch(dashboardBudgetSummaryProvider);
    final achievementMetrics = ref.watch(achievementMetricsProvider);
    final challenges = ref.watch(challengesSnapshotProvider);
    final setupProfile = ref
        .watch(setupProfileProvider)
        .whenOrNull(data: (profile) => profile);
    final savingsGoal = ref.watch(savingsGoalProvider);
    final savingsSummary = snapshot == null || savingsGoal == null
        ? null
        : ref
              .watch(savingsPlanEngineProvider)
              .calculate(
                goal: savingsGoal,
                monthlyIncome: snapshot.monthlyIncome,
                fixedCommitments: snapshot.fixedCommitments,
                spentSoFar: snapshot.spentSoFar,
                daysRemaining: snapshot.daysRemaining,
                now: DateTime.now(),
              );

    return AppPageShell(
      bottomNavigation: AppBottomNav(
        selected: AppNavDestination.home,
        onAddExpense: () => _openExpenseCapture(context, ref),
        onSelected: (destination) => _handleDestination(context, destination),
      ),
      child: snapshot == null || budget == null
          ? _DashboardEmptyState(
              onAddExpense: () => _openExpenseCapture(context, ref),
            )
          : _DashboardContent(
              snapshot: snapshot,
              budget: budget,
              savingsGoal: savingsGoal,
              savingsSummary: savingsSummary,
              achievementMetrics: achievementMetrics,
              challenges: challenges,
              commitmentsCount: setupProfile?.commitments.length ?? 0,
              onAddExpense: () => _openExpenseCapture(context, ref),
              onOpenSavings: () => context.go('/savings'),
              onOpenAchievements: () => context.go('/insights?tab=achievements'),
            ),
    );
  }

  Future<void> _openExpenseCapture(BuildContext context, WidgetRef ref) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final categories = ref.read(enabledExpenseCategoryNamesProvider);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: ExpenseCaptureSheet(
            categories: categories,
            onSave: (draft) {
              return ref
                  .read(dashboardControllerProvider.notifier)
                  .addExpense(draft);
            },
          ),
        );
      },
    );
  }

  void _handleDestination(BuildContext context, AppNavDestination destination) {
    switch (destination) {
      case AppNavDestination.home:
        return;
      case AppNavDestination.insights:
        context.go('/insights');
        return;
      case AppNavDestination.plan:
        context.go('/savings');
        return;
      case AppNavDestination.settings:
        context.go('/settings');
        return;
    }
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.snapshot,
    required this.budget,
    required this.savingsGoal,
    required this.savingsSummary,
    required this.achievementMetrics,
    required this.challenges,
    required this.commitmentsCount,
    required this.onAddExpense,
    required this.onOpenSavings,
    required this.onOpenAchievements,
  });

  final DashboardSnapshot snapshot;
  final BudgetSummary budget;
  final SavingsGoal? savingsGoal;
  final SavingsGoalSummary? savingsSummary;
  final AchievementMetrics? achievementMetrics;
  final ChallengesSnapshot? challenges;
  final int commitmentsCount;
  final VoidCallback onAddExpense;
  final VoidCallback onOpenSavings;
  final VoidCallback onOpenAchievements;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DashboardHeader(
          userName: snapshot.userName,
          monthLabel: snapshot.monthLabel,
        ),
        const SizedBox(height: AppSpacing.md),
        _AdviceNotification(advice: snapshot.advice),
        if (achievementMetrics != null && challenges != null) ...[
          const SizedBox(height: AppSpacing.md),
          ChallengesPanel(
            snapshot: challenges!,
            recordingStreak: achievementMetrics!.recordingStreak,
            onOpenAchievements: onOpenAchievements,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        _SummaryPanel(
          snapshot: snapshot,
          budget: budget,
          onAddExpense: onAddExpense,
        ),
        const SizedBox(height: AppSpacing.lg),
        _PlanMiniPanel(
          goal: savingsGoal,
          summary: savingsSummary,
          fixedCommitments: snapshot.fixedCommitments,
          commitmentsCount: commitmentsCount,
          onOpenSavings: onOpenSavings,
        ),
        const SizedBox(height: AppSpacing.lg),
        _RecentExpensesPanel(expenses: snapshot.recentExpenses),
      ],
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.userName, required this.monthLabel});

  final String userName;
  final String monthLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          child: const Icon(
            Icons.account_balance_wallet_outlined,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('مصروفي', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'أهلا $userName، خطة $monthLabel',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryPanel extends StatelessWidget {
  const _SummaryPanel({
    required this.snapshot,
    required this.budget,
    required this.onAddExpense,
  });

  final DashboardSnapshot snapshot;
  final BudgetSummary budget;
  final VoidCallback onAddExpense;

  @override
  Widget build(BuildContext context) {
    final todaySpent = budget.spentToday;
    final todayCapacity = math.max(0.0, todaySpent + budget.dailyAvailable);
    final meterCapacity = todaySpent > 0
      ? math.max(todaySpent, todayCapacity)
      : todayCapacity;
    final todayProgress = meterCapacity <= 0
        ? 0.0
      : (todaySpent / meterCapacity).clamp(0.0, 1.0).toDouble();
    final planState = _planStateForBudget(budget);

    return Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: planState.surfaceColor,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: planState.color.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(
            color: planState.color.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: planState.color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Icon(planState.icon, color: planState.color, size: 23),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ميزانية النهارده',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      planState.title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: planState.color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'المرتب',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            alignment: Alignment.centerRight,
            fit: BoxFit.scaleDown,
            child: Text(
              '${_formatAmount(snapshot.monthlyIncome)} جنيه',
              maxLines: 1,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: AppColors.textPrimary,
                height: 0.96,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _planBasisText(snapshot),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textPrimary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppBudgetMeter(
            label: 'صرف اليوم',
            percentLabel: todaySpent > 0
                ? _todayMeterLabel(
                    todaySpent: todaySpent,
                    todayCapacity: todayCapacity,
                    budget: budget,
                  )
                : 'لسه مفيش صرف النهارده',
            progress: todayProgress,
            color: planState.color,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _todayProgressHint(budget: budget, todaySpent: todaySpent),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          _AllowanceBreakdown(budget: budget),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            key: const Key('open-expense-capture'),
            onPressed: onAddExpense,
            icon: const Icon(Icons.mic_rounded),
            label: const Text('سجل مصروف'),
            style: FilledButton.styleFrom(
              backgroundColor: planState.color,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdviceNotification extends StatelessWidget {
  const _AdviceNotification({required this.advice});

  final AdvicePreview advice;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.16)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.notifications_none_rounded,
              color: AppColors.secondary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  advice.eyebrow,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textWarm,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _shortAdvice(advice),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _planBasisText(DashboardSnapshot snapshot) {
  final parts = <String>[];
  if (snapshot.fixedCommitments > 0) {
    parts.add('التزامات ${_currency(snapshot.fixedCommitments)}');
  }
  if (snapshot.plannedSaving > 0) {
    parts.add('توفير ${_currency(snapshot.plannedSaving)}');
  }

  if (parts.isEmpty) {
    return 'ميزانية اليوم محسوبة من يوم تجدد القبض والمصروفات المسجلة.';
  }

  return 'ميزانية اليوم محسوبة من يوم تجدد القبض بعد ${parts.join(' • ')}.';
}

String _shortAdvice(AdvicePreview advice) {
  final title = advice.title.trim();
  final reason = advice.reason.trim();

  if (reason.isEmpty) {
    return title;
  }

  return '$title. $reason';
}

String _todayProgressHint({required BudgetSummary budget, required double todaySpent}) {
  if (todaySpent <= 0) {
    if (budget.hasSavedBalance) {
      return 'معاك ${_currency(budget.savedFromPreviousDays)} موفر من الأيام اللي فاتت فوق حد النهارده.';
    }

    if (budget.deficitFromPreviousDays > 0) {
      return 'عندك عجز مرحل ${_currency(budget.deficitFromPreviousDays)} قبل أي صرف جديد.';
    }

    return 'ابدأ بأول مصروف علشان ميزانية اليوم تفضل واضحة.';
  }

  if (budget.currentDeficit > 0) {
    return 'أنت فوق المتاح الحالي بـ ${_currency(budget.currentDeficit)}.';
  }

  if (budget.hasSavedBalance) {
    return 'باقي ${_currency(budget.dailyAvailable)}، منهم ${_currency(budget.savedFromPreviousDays)} موفر من الأيام اللي فاتت.';
  }

  return 'باقي ${_currency(budget.dailyAvailable)} من المتاح الحالي.';
}

String _todayMeterLabel({
  required double todaySpent,
  required double todayCapacity,
  required BudgetSummary budget,
}) {
  if (budget.currentDeficit > 0) {
    return 'صرفت ${_formatAmount(todaySpent)} وعليك عجز ${_currency(budget.currentDeficit)}';
  }

  return 'صرفت ${_formatAmount(todaySpent)} من ${_currency(todayCapacity)}';
}

class _PlanVisualState {
  const _PlanVisualState({
    required this.title,
    required this.color,
    required this.surfaceColor,
    required this.icon,
  });

  final String title;
  final Color color;
  final Color surfaceColor;
  final IconData icon;
}

_PlanVisualState _planStateForBudget(BudgetSummary budget) {
  if (budget.isCurrentlyNegative) {
    return _PlanVisualState(
      title: 'أنت داخل عجز',
      color: AppColors.error,
      surfaceColor: AppColors.error.withValues(alpha: 0.07),
      icon: Icons.priority_high_rounded,
    );
  }

  if (budget.deficitFromPreviousDays > 0) {
    return _PlanVisualState(
      title: 'بتعوض عجز سابق',
      color: AppColors.secondary,
      surfaceColor: AppColors.secondary.withValues(alpha: 0.08),
      icon: Icons.trending_down_rounded,
    );
  }

  if (budget.dailyAvailable < math.max(180, budget.baseDailyLimit * 0.35)) {
    return _PlanVisualState(
      title: 'خلي الصرف ضروري',
      color: AppColors.secondary,
      surfaceColor: AppColors.secondary.withValues(alpha: 0.08),
      icon: Icons.timelapse_rounded,
    );
  }

  return _PlanVisualState(
    title: 'ممتازة',
    color: AppColors.primary,
    surfaceColor: AppColors.primary.withValues(alpha: 0.07),
    icon: Icons.check_circle_outline_rounded,
  );
}

class _AllowanceBreakdown extends StatelessWidget {
  const _AllowanceBreakdown({required this.budget});

  final BudgetSummary budget;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _BudgetFactChip(
          label: 'حد اليوم',
          value: _currency(budget.baseDailyLimit),
          tone: AppColors.primary,
        ),
        _BudgetFactChip(
          label: budget.carryoverBalance >= 0 ? 'الموفر السابق' : 'العجز المرحل',
          value: _currency(budget.carryoverBalance.abs()),
          tone: budget.carryoverBalance >= 0
              ? AppColors.info
              : AppColors.secondary,
        ),
        _BudgetFactChip(
          label: budget.dailyAvailable >= 0 ? 'المتاح الآن' : 'العجز الحالي',
          value: _currency(budget.dailyAvailable.abs()),
          tone: budget.dailyAvailable >= 0 ? AppColors.primary : AppColors.error,
        ),
      ],
    );
  }
}

class _BudgetFactChip extends StatelessWidget {
  const _BudgetFactChip({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final String value;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 112),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: tone.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: tone,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanMiniPanel extends StatelessWidget {
  const _PlanMiniPanel({
    required this.goal,
    required this.summary,
    required this.fixedCommitments,
    required this.commitmentsCount,
    required this.onOpenSavings,
  });

  final SavingsGoal? goal;
  final SavingsGoalSummary? summary;
  final double fixedCommitments;
  final int commitmentsCount;
  final VoidCallback onOpenSavings;

  @override
  Widget build(BuildContext context) {
    final hasGoal = goal != null && summary != null && goal!.targetAmount > 0;
    final hasCommitments = fixedCommitments > 0 && commitmentsCount > 0;
    final toneColor = !hasGoal
        ? hasCommitments
              ? AppColors.primary
              : AppColors.info
        : switch (summary!.status) {
            SavingsGoalStatus.excellent => AppColors.primary,
            SavingsGoalStatus.needsAttention => AppColors.secondary,
            SavingsGoalStatus.unrealistic => AppColors.error,
          };

    return AppSurfaceCard(
      backgroundColor: AppColors.surface,
      child: InkWell(
        key: const Key('dashboard-plan-summary'),
        borderRadius: BorderRadius.circular(AppRadii.card),
        onTap: onOpenSavings,
        child: Padding(
          padding: EdgeInsets.zero,
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: toneColor.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Icon(Icons.flag_outlined, color: toneColor, size: 21),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ملخص الخطة',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _planSummaryText(
                        goal: goal,
                        hasGoal: hasGoal,
                        hasCommitments: hasCommitments,
                        fixedCommitments: fixedCommitments,
                        commitmentsCount: commitmentsCount,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(Icons.chevron_left_rounded, color: toneColor),
            ],
          ),
        ),
      ),
    );
  }
}

String _planSummaryText({
  required SavingsGoal? goal,
  required bool hasGoal,
  required bool hasCommitments,
  required double fixedCommitments,
  required int commitmentsCount,
}) {
  final parts = <String>[];
  if (hasGoal) {
    parts.add(
      'وفرت ${_formatAmount(goal!.currentSavedAmount)} من ${_currency(goal.targetAmount)}',
    );
  }
  if (hasCommitments) {
    parts.add(
      'التزامات $commitmentsCount بقيمة ${_currency(fixedCommitments)}',
    );
  }

  if (parts.isEmpty) {
    return 'أضف هدف توفير أو التزامات عشان ميزانية اليوم تبقى أدق.';
  }

  return parts.join(' • ');
}

class _RecentExpensesPanel extends StatelessWidget {
  const _RecentExpensesPanel({required this.expenses});

  final List<ExpensePreview> expenses;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'آخر المصروفات',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Text(
                'اليوميات',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (expenses.isEmpty)
            Text(
              'لسه مفيش مصروفات.',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            for (final expense in expenses) ...[
              _ExpenseRow(expense: expense),
              if (expense != expenses.last)
                const Divider(height: AppSpacing.lg, color: AppColors.divider),
            ],
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.expense});

  final ExpensePreview expense;

  @override
  Widget build(BuildContext context) {
    final toneColor = switch (expense.tone) {
      ExpenseTone.success => AppColors.primary,
      ExpenseTone.warning => AppColors.secondary,
      ExpenseTone.neutral => AppColors.info,
    };

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: toneColor.withValues(alpha: 0.11),
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          child: Icon(
            _iconForExpense(expense.title),
            color: toneColor,
            size: 21,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                expense.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${expense.meta} • ${expense.status}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          _currency(expense.amount),
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

class _DashboardEmptyState extends StatelessWidget {
  const _DashboardEmptyState({required this.onAddExpense});

  final VoidCallback onAddExpense;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.wallet_outlined, color: AppColors.primary, size: 34),
          const SizedBox(height: AppSpacing.md),
          Text('ابدأ خطة الشهر', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'أدخل مرتبك فقط، وباقي التفاصيل تقدر تضيفها لاحقًا.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: onAddExpense,
            icon: const Icon(Icons.mic_rounded),
            label: const Text('سجل مصروف'),
          ),
        ],
      ),
    );
  }
}

IconData _iconForExpense(String title) {
  if (title.contains(ExpenseCategories.transport) ||
      title.contains('مواصلات')) {
    return Icons.directions_bus_filled_outlined;
  }
  if (title.contains(ExpenseCategories.coffee) || title.contains('قهوة')) {
    return Icons.local_cafe_outlined;
  }
  if (title.contains(ExpenseCategories.grocery) || title.contains('بقالة')) {
    return Icons.shopping_basket_outlined;
  }
  if (title.contains(ExpenseCategories.food) || title.contains('أكل')) {
    return Icons.restaurant_outlined;
  }
  if (title.contains(ExpenseCategories.bills) || title.contains('فواتير')) {
    return Icons.receipt_long_outlined;
  }
  if (title.contains(ExpenseCategories.health) || title.contains('صحة')) {
    return Icons.medical_services_outlined;
  }
  if (title.contains(ExpenseCategories.entertainment) ||
      title.contains('ترفيه')) {
    return Icons.local_activity_outlined;
  }

  return Icons.payments_outlined;
}

String _currency(double amount) {
  return '${_formatAmount(amount)} جنيه';
}

String _formatAmount(double amount) {
  final value = amount.round().toString();
  return value.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
}
