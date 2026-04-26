import 'package:flutter/material.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/ui/ui.dart';
import '../../../challenges/domain/challenge_models.dart';
import '../../../challenges/presentation/widgets/challenges_panel.dart';
import '../../../insights/domain/insights_models.dart';
import '../../domain/achievement_models.dart';

class AchievementsTab extends StatelessWidget {
  const AchievementsTab({
    required this.metrics,
    required this.challenges,
    required this.weeklySummary,
    super.key,
  });

  final AchievementMetrics metrics;
  final ChallengesSnapshot challenges;
  final PeriodSpendSummary weeklySummary;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('achievements-view'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RecordingStreakHero(recordingStreak: metrics.recordingStreak),
        const SizedBox(height: AppSpacing.lg),
        Text('التحدي الحالي', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        ChallengePreviewCard(
          key: const Key('achievements-current-challenge'),
          challenge: challenges.currentChallenge,
        ),
        const SizedBox(height: AppSpacing.lg),
        _WeeklySummaryCard(summary: weeklySummary),
        const SizedBox(height: AppSpacing.lg),
        _AchievementStatsSection(metrics: metrics),
        const SizedBox(height: AppSpacing.lg),
        _BadgeGrid(badges: metrics.badges),
      ],
    );
  }
}

class _RecordingStreakHero extends StatelessWidget {
  const _RecordingStreakHero({required this.recordingStreak});

  final RecordingStreakSummary recordingStreak;

  @override
  Widget build(BuildContext context) {
    final hasStreak = recordingStreak.currentStreak > 0;
    final tone = hasStreak ? AppColors.secondary : AppColors.info;

    return Container(
      key: const Key('achievements-streak-hero'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: tone.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                hasStreak
                    ? Icons.local_fire_department_rounded
                    : Icons.bolt_rounded,
                color: tone,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'سلسلة التسجيل',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: tone,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            _headline(recordingStreak),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            _subheadline(recordingStreak),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({required this.summary});

  final PeriodSpendSummary summary;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      key: const Key('achievements-weekly-summary'),
      backgroundColor: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('آخر ملخص أسبوعي', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Text(
            summary.rating.label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.info,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            summary.message,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.4),
          ),
          const SizedBox(height: AppSpacing.md),
          _MetricRow(label: 'صرفت', value: _currency(summary.spent)),
          const SizedBox(height: AppSpacing.sm),
          _MetricRow(label: 'وفرت عن الخطة', value: _currency(summary.planDifference.abs())),
          const SizedBox(height: AppSpacing.sm),
          _MetricRow(label: 'أعلى فئة', value: summary.topCategory),
        ],
      ),
    );
  }
}

class _AchievementStatsSection extends StatelessWidget {
  const _AchievementStatsSection({required this.metrics});

  final AchievementMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('إحصاءات الإنجاز', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _StatCard(
              title: 'أطول سلسلة التزام',
              value: _dayCount(metrics.longestComplianceStreak),
              subtitle: 'أيام قفلت بدون عجز',
            ),
            _StatCard(
              title: 'إجمالي الأيام الملتزم فيها',
              value: _dayCount(metrics.totalCompliantDays),
              subtitle: 'من بداية استخدامك',
            ),
            _StatCard(
              title: 'أفضل أسبوع',
              value: metrics.bestWeek == null
                  ? 'لسه مفيش'
                  : _currency(metrics.bestWeek!.savedAmount),
              subtitle: metrics.bestWeek == null
                  ? 'سجّل أسبوع كامل علشان يظهر'
                  : '${metrics.bestWeek!.start.day}/${metrics.bestWeek!.start.month} - ${metrics.bestWeek!.endInclusive.day}/${metrics.bestWeek!.endInclusive.month}',
            ),
          ],
        ),
      ],
    );
  }
}

class _BadgeGrid extends StatelessWidget {
  const _BadgeGrid({required this.badges});

  final List<AchievementBadge> badges;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('شاراتك', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          key: const Key('achievements-badge-grid'),
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final badge in badges)
              SizedBox(width: 160, child: _BadgeCard(badge: badge)),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.badge});

  final AchievementBadge badge;

  @override
  Widget build(BuildContext context) {
    final color = badge.isUnlocked ? AppColors.primary : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: badge.isUnlocked
            ? AppColors.primary.withValues(alpha: 0.07)
            : AppColors.backgroundSoft,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: color.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            badge.isUnlocked
                ? Icons.workspace_premium_rounded
                : Icons.workspace_premium_outlined,
            color: color,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(badge.title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            badge.description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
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
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

String _headline(RecordingStreakSummary streak) {
  if (streak.currentStreak > 0) {
    return '${_dayCount(streak.currentStreak)} تسجيل متواصل';
  }

  if (streak.totalExpenses > 0) {
    return 'سجّل مصروف النهارده';
  }

  return 'ابدأ أول سلسلة تسجيل';
}

String _subheadline(RecordingStreakSummary streak) {
  if (streak.currentStreak > 0) {
    return 'أحسن سلسلة وصلت لها ${_dayCount(streak.longestStreak)}، ودي فرصة تكسر رقمك الحالي.';
  }

  if (streak.totalExpenses > 0) {
    return 'مجرد تسجيل مصروف واحد النهارده هيشغّل الستريك من جديد.';
  }

  return 'الستريك عندك بيتحسب لما تسجّل مصروف فعلي، مش بمجرد فتح التطبيق.';
}

String _currency(double amount) {
  final value = amount.round().toString();
  final formatted = value.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
  return '$formatted جنيه';
}

String _dayCount(int days) {
  if (days <= 0) {
    return '0 يوم';
  }
  if (days == 1) {
    return 'يوم واحد';
  }
  if (days == 2) {
    return 'يومين';
  }
  return '$days أيام';
}