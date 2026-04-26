import 'package:flutter/material.dart';

import '../design_system/design_system.dart';

enum AppFeatureChipTone { primary, secondary, neutral }

class AppFeatureChip extends StatelessWidget {
  const AppFeatureChip({
    required this.label,
    this.icon,
    this.tone = AppFeatureChipTone.neutral,
    super.key,
  });

  final String label;
  final IconData? icon;
  final AppFeatureChipTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = _colorsForTone(tone);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: colors.foreground),
            const SizedBox(width: AppSpacing.sm),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  _ChipColors _colorsForTone(AppFeatureChipTone tone) {
    return switch (tone) {
      AppFeatureChipTone.primary => const _ChipColors(
        background: Color(0x1F176B57),
        foreground: AppColors.primary,
        border: Color(0x33176B57),
      ),
      AppFeatureChipTone.secondary => const _ChipColors(
        background: Color(0x1FB56A2B),
        foreground: AppColors.textWarm,
        border: Color(0x33B56A2B),
      ),
      AppFeatureChipTone.neutral => const _ChipColors(
        background: AppColors.backgroundSoft,
        foreground: AppColors.textSecondary,
        border: AppColors.border,
      ),
    };
  }
}

class _ChipColors {
  const _ChipColors({
    required this.background,
    required this.foreground,
    required this.border,
  });

  final Color background;
  final Color foreground;
  final Color border;
}
