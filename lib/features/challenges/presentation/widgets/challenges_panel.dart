import 'package:flutter/material.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/ui/ui.dart';
import '../../../achievements/domain/achievement_models.dart';
import '../../domain/challenge_models.dart';

class ChallengesPanel extends StatelessWidget {
  const ChallengesPanel({
    required this.snapshot,
    required this.recordingStreak,
    required this.onOpenAchievements,
    super.key,
  });

  final ChallengesSnapshot snapshot;
  final RecordingStreakSummary recordingStreak;
  final VoidCallback onOpenAchievements;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      key: const Key('dashboard-challenges-panel'),
      backgroundColor: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تحدياتك',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _streakCopy(recordingStreak),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              TextButton.icon(
                key: const Key('dashboard-open-achievements'),
                onPressed: onOpenAchievements,
                icon: const Icon(Icons.emoji_events_outlined),
                label: const Text('إنجازاتي'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var index = 0; index < snapshot.challenges.length; index++) ...[
                  SizedBox(
                    width: 248,
                    child: ChallengePreviewCard(challenge: snapshot.challenges[index]),
                  ),
                  if (index != snapshot.challenges.length - 1)
                    const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ChallengePreviewCard extends StatelessWidget {
  const ChallengePreviewCard({required this.challenge, super.key});

  final ChallengeSnapshot challenge;

  @override
  Widget build(BuildContext context) {
    final tone = _toneForChallenge(challenge);

    return Container(
      key: Key('challenge-${challenge.type.name}'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tone.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: tone.color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: tone.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Icon(tone.icon, color: tone.color, size: 20),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      challenge.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _statusLabel(challenge.status),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: tone.color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            challenge.progressLabel,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            challenge.message,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: SizedBox(
              height: 8,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: AppColors.backgroundSoft),
                  FractionallySizedBox(
                    alignment: Alignment.centerRight,
                    widthFactor: challenge.progressRatio.clamp(0.0, 1.0),
                    child: ColoredBox(color: tone.color),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChallengeTone {
  const _ChallengeTone({
    required this.color,
    required this.surface,
    required this.icon,
  });

  final Color color;
  final Color surface;
  final IconData icon;
}

_ChallengeTone _toneForChallenge(ChallengeSnapshot challenge) {
  if (challenge.isLocked) {
    return _ChallengeTone(
      color: AppColors.textSecondary,
      surface: AppColors.backgroundSoft,
      icon: Icons.lock_outline_rounded,
    );
  }

  if (challenge.isCompleted) {
    return _ChallengeTone(
      color: AppColors.primary,
      surface: AppColors.primary.withValues(alpha: 0.07),
      icon: Icons.check_circle_outline_rounded,
    );
  }

  return switch (challenge.type) {
    ChallengeType.sevenDayCommitment => _ChallengeTone(
      color: AppColors.primary,
      surface: AppColors.primary.withValues(alpha: 0.07),
      icon: Icons.track_changes_rounded,
    ),
    ChallengeType.saveAmountThisWeek => _ChallengeTone(
      color: AppColors.info,
      surface: AppColors.info.withValues(alpha: 0.08),
      icon: Icons.savings_outlined,
    ),
    ChallengeType.reduceTopCategory => _ChallengeTone(
      color: AppColors.secondary,
      surface: AppColors.secondary.withValues(alpha: 0.08),
      icon: Icons.restaurant_menu_rounded,
    ),
  };
}

String _statusLabel(ChallengeStatus status) {
  return switch (status) {
    ChallengeStatus.active => 'شغال دلوقتي',
    ChallengeStatus.completed => 'تم',
    ChallengeStatus.locked => 'لسه',
  };
}

String _streakCopy(RecordingStreakSummary recordingStreak) {
  if (recordingStreak.currentStreak > 0) {
    return '${_dayLabel(recordingStreak.currentStreak)} تسجيل متواصل.';
  }

  if (recordingStreak.totalExpenses > 0) {
    return 'سجّل مصروف النهارده علشان تبدأ سلسلة جديدة.';
  }

  return 'ابدأ أول سلسلة تسجيل من أول مصروف تسجله.';
}

String _dayLabel(int days) {
  if (days == 1) {
    return 'يوم واحد';
  }
  if (days == 2) {
    return 'يومين';
  }
  return '$days أيام';
}