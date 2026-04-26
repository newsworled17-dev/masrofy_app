import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/ui/ui.dart';
import '../../../achievements/presentation/providers/achievement_providers.dart';
import '../../../achievements/presentation/widgets/achievements_tab.dart';
import '../../../challenges/presentation/providers/challenge_providers.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../expenses/presentation/providers/expense_providers.dart';
import '../../../expenses/presentation/widgets/expense_capture_sheet.dart';
import '../../domain/insights_models.dart';
import '../providers/insights_providers.dart';

class InsightsPage extends ConsumerWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(insightsSnapshotProvider);

    return AppPageShell(
      bottomNavigation: AppBottomNav(
        selected: AppNavDestination.insights,
        onAddExpense: () => _openExpenseCapture(context, ref),
        onSelected: (destination) => _handleDestination(context, destination),
      ),
      child: snapshot == null
          ? const _InsightsEmptyState()
          : _InsightsContent(snapshot: snapshot),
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
        context.go('/');
        return;
      case AppNavDestination.insights:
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

class _InsightsContent extends ConsumerWidget {
  const _InsightsContent({required this.snapshot});

  final InsightsSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achievementMetrics = ref.watch(achievementMetricsProvider);
    final challenges = ref.watch(challengesSnapshotProvider);
    final initialTab =
        GoRouterState.of(context).uri.queryParameters['tab'] == 'achievements'
        ? 1
        : 0;

    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Builder(
        builder: (context) {
          final controller = DefaultTabController.of(context);
          return AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final selectedTab = controller.index;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _InsightsHeader(),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.card),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const TabBar(
                      key: Key('insights-tabs'),
                      dividerColor: Colors.transparent,
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelColor: AppColors.primary,
                      unselectedLabelColor: AppColors.textSecondary,
                      tabs: [
                        Tab(text: 'تحليل'),
                        Tab(text: 'إنجازاتي'),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (selectedTab == 0)
                    _InsightsOverviewContent(snapshot: snapshot)
                  else if (achievementMetrics != null && challenges != null)
                    AchievementsTab(
                      metrics: achievementMetrics,
                      challenges: challenges,
                      weeklySummary: snapshot.weeklySummary,
                    )
                  else
                    const _InsightsEmptyState(),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _InsightsOverviewContent extends StatelessWidget {
  const _InsightsOverviewContent({required this.snapshot});

  final InsightsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PrimaryInsightPanel(insight: snapshot.primaryInsight),
        const SizedBox(height: AppSpacing.lg),
        _PeriodSummariesSection(snapshot: snapshot),
        const SizedBox(height: AppSpacing.lg),
        _ForecastPanel(forecast: snapshot.monthlyForecast),
        const SizedBox(height: AppSpacing.lg),
        _CategoryPanel(categories: snapshot.categorySummaries),
        const SizedBox(height: AppSpacing.lg),
        _AdviceList(insights: snapshot.allInsights),
      ],
    );
  }
}

class _InsightsHeader extends StatelessWidget {
  const _InsightsHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          child: const Icon(
            Icons.pie_chart_outline_rounded,
            color: AppColors.info,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('تحليل', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'قراءة سريعة لدورة المرتب الحالية.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PrimaryInsightPanel extends StatelessWidget {
  const _PrimaryInsightPanel({required this.insight});

  final InsightItem insight;

  @override
  Widget build(BuildContext context) {
    final tone = _toneForInsight(insight.type);

    return Container(
      key: const Key('insights-primary-decision'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tone.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: tone.color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(tone.icon, color: tone.color),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'قرار اليوم',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: tone.color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(insight.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          Text(
            insight.reason,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(height: 1.45),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            insight.action,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ForecastPanel extends StatelessWidget {
  const _ForecastPanel({required this.forecast});

  final MonthlyForecast forecast;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'توقع نهاية الدورة',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          _MetricRow(
            label: 'المتوقع',
            value: _currency(forecast.expectedTotalSpend),
          ),
          const Divider(height: AppSpacing.lg, color: AppColors.divider),
          _MetricRow(
            label: 'المتوسط اليومي',
            value: _currency(forecast.averageDailySpend),
          ),
          const Divider(height: AppSpacing.lg, color: AppColors.divider),
          _MetricRow(label: 'الحد الآمن', value: _currency(forecast.planLimit)),
        ],
      ),
    );
  }
}

class _PeriodSummariesSection extends StatelessWidget {
  const _PeriodSummariesSection({required this.snapshot});

  final InsightsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PeriodSummaryCard(summary: snapshot.dailySummary),
        const SizedBox(height: AppSpacing.md),
        _PeriodSummaryCard(summary: snapshot.weeklySummary),
        const SizedBox(height: AppSpacing.md),
        _PeriodSummaryCard(summary: snapshot.monthlySummary),
      ],
    );
  }
}

class _PeriodSummaryCard extends StatelessWidget {
  const _PeriodSummaryCard({required this.summary});

  final PeriodSpendSummary summary;

  @override
  Widget build(BuildContext context) {
    final tone = _toneForSummary(summary.rating);

    return Container(
      key: Key('summary-${summary.period.name}'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tone.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: tone.color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(tone.icon, color: tone.color),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  summary.period.label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: tone.color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                summary.rating.label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tone.color,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _MetricRow(label: 'صرفت', value: _currency(summary.spent)),
          const SizedBox(height: AppSpacing.sm),
          _MetricRow(label: 'الميزانية', value: _currency(summary.budget)),
          const SizedBox(height: AppSpacing.sm),
          _MetricRow(
            label: summary.isUnderBudget ? 'وفرت عن الخطة' : 'زدت عن الخطة',
            value: _currency(summary.planDifference.abs()),
          ),
          const SizedBox(height: AppSpacing.sm),
          _MetricRow(
            label: 'مقارنة بـ ${summary.comparison.label}',
            value: _comparisonText(summary.comparison),
          ),
          const SizedBox(height: AppSpacing.sm),
          _MetricRow(label: 'أعلى فئة', value: summary.topCategory),
          if (summary.bestDayLabel != null) ...[
            const SizedBox(height: AppSpacing.sm),
            _MetricRow(label: 'أفضل يوم', value: summary.bestDayLabel!),
          ],
          const SizedBox(height: AppSpacing.sm),
          _MetricRow(
            label: 'هدف التوفير',
            value: summary.savingsOnTrack
                ? 'لسه في المسار ✅'
                : 'محتاج تهدي شوية',
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            summary.message,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              height: 1.4,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryPanel extends StatelessWidget {
  const _CategoryPanel({required this.categories});

  final List<CategorySpendSummary> categories;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'الصرف حسب الفئة',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          if (categories.isEmpty)
            Text(
              'لسه مفيش مصروفات كفاية للتحليل.',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            for (final category in categories) ...[
              _CategoryBar(summary: category),
              if (category != categories.last)
                const SizedBox(height: AppSpacing.md),
            ],
        ],
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.summary});

  final CategorySpendSummary summary;

  @override
  Widget build(BuildContext context) {
    final percent = summary.percent.clamp(0.0, 1.0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                summary.category,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Text(
              '${_currency(summary.total)} • ${_formatPercent(percent)}',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          child: SizedBox(
            height: 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: AppColors.backgroundSoft),
                FractionallySizedBox(
                  alignment: Alignment.centerRight,
                  widthFactor: percent,
                  child: const ColoredBox(color: AppColors.info),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AdviceList extends StatelessWidget {
  const _AdviceList({required this.insights});

  final List<InsightItem> insights;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('النصائح', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          for (final insight in insights) ...[
            _AdviceRow(insight: insight),
            if (insight != insights.last)
              const Divider(height: AppSpacing.lg, color: AppColors.divider),
          ],
        ],
      ),
    );
  }
}

class _AdviceRow extends StatelessWidget {
  const _AdviceRow({required this.insight});

  final InsightItem insight;

  @override
  Widget build(BuildContext context) {
    final tone = _toneForInsight(insight.type);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(tone.icon, color: tone.color, size: 20),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                insight.title,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                insight.reason,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

class _InsightsEmptyState extends StatelessWidget {
  const _InsightsEmptyState();

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.pie_chart_outline_rounded,
            color: AppColors.info,
            size: 34,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'التحليل غير جاهز',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'أكمل الإعداد وسجل مصروفاتك عشان تظهر النصائح.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _InsightTone {
  const _InsightTone({
    required this.color,
    required this.surface,
    required this.icon,
  });

  final Color color;
  final Color surface;
  final IconData icon;
}

_InsightTone _toneForInsight(InsightType type) {
  return switch (type) {
    InsightType.success => _InsightTone(
      color: AppColors.primary,
      surface: AppColors.primary.withValues(alpha: 0.07),
      icon: Icons.check_circle_outline_rounded,
    ),
    InsightType.warning => _InsightTone(
      color: AppColors.error,
      surface: AppColors.error.withValues(alpha: 0.07),
      icon: Icons.priority_high_rounded,
    ),
    InsightType.info => _InsightTone(
      color: AppColors.info,
      surface: AppColors.info.withValues(alpha: 0.07),
      icon: Icons.info_outline_rounded,
    ),
  };
}

_InsightTone _toneForSummary(SummaryRating rating) {
  return switch (rating) {
    SummaryRating.excellent => _InsightTone(
      color: AppColors.primary,
      surface: AppColors.primary.withValues(alpha: 0.07),
      icon: Icons.check_circle_outline_rounded,
    ),
    SummaryRating.good => _InsightTone(
      color: AppColors.info,
      surface: AppColors.info.withValues(alpha: 0.07),
      icon: Icons.thumb_up_alt_outlined,
    ),
    SummaryRating.needsCalm => _InsightTone(
      color: AppColors.secondary,
      surface: AppColors.secondary.withValues(alpha: 0.08),
      icon: Icons.timelapse_rounded,
    ),
    SummaryRating.offTrack => _InsightTone(
      color: AppColors.error,
      surface: AppColors.error.withValues(alpha: 0.07),
      icon: Icons.warning_amber_rounded,
    ),
  };
}

String _comparisonText(PeriodComparison comparison) {
  if (comparison.difference == 0) {
    return 'نفس المستوى';
  }

  final direction = comparison.isHigher ? 'أعلى' : 'أقل';
  return '$direction بـ ${_currency(comparison.difference.abs())}';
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

String _formatPercent(double value) {
  return '${(value * 100).round()}%';
}
