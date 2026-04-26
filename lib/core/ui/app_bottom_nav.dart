import 'package:flutter/material.dart';

import '../design_system/design_system.dart';

enum AppNavDestination { home, insights, plan, settings }

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    required this.selected,
    required this.onSelected,
    required this.onAddExpense,
    super.key,
  });

  final AppNavDestination selected;
  final ValueChanged<AppNavDestination> onSelected;
  final VoidCallback onAddExpense;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 96,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          _BottomBarItem(
            icon: Icons.home_rounded,
            label: 'الرئيسية',
            selected: selected == AppNavDestination.home,
            onTap: () => onSelected(AppNavDestination.home),
          ),
          _BottomBarItem(
            icon: Icons.pie_chart_outline_rounded,
            label: 'تحليل',
            selected: selected == AppNavDestination.insights,
            onTap: () => onSelected(AppNavDestination.insights),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Tooltip(
              message: 'سجل مصروف',
              child: FilledButton(
                key: const Key('bottom-expense-capture'),
                onPressed: onAddExpense,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(58, 58),
                  shape: const CircleBorder(),
                  padding: EdgeInsets.zero,
                ),
                child: const Icon(Icons.mic_rounded, size: 27),
              ),
            ),
          ),
          _BottomBarItem(
            icon: Icons.flag_outlined,
            label: 'الخطة',
            selected: selected == AppNavDestination.plan,
            onTap: () => onSelected(AppNavDestination.plan),
          ),
          _BottomBarItem(
            icon: Icons.settings_outlined,
            label: 'الإعدادات',
            selected: selected == AppNavDestination.settings,
            onTap: () => onSelected(AppNavDestination.settings),
          ),
        ],
      ),
    );
  }
}

class _BottomBarItem extends StatelessWidget {
  const _BottomBarItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onTap,
        child: SizedBox(
          height: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: selected ? 23 : 21),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
