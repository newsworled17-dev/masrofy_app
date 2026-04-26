import 'package:flutter/material.dart';

import '../design_system/design_system.dart';

class AppBudgetMeter extends StatelessWidget {
  const AppBudgetMeter({
    required this.label,
    required this.percentLabel,
    required this.progress,
    this.color = AppColors.primary,
    super.key,
  });

  final String label;
  final String percentLabel;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress.clamp(0.0, 1.0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
            ),
            Text(
              percentLabel,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          child: SizedBox(
            height: 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: AppColors.backgroundSoft),
                FractionallySizedBox(
                  alignment: Alignment.centerRight,
                  widthFactor: clampedProgress,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
