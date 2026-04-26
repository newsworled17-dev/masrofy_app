import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/ui/ui.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../expenses/presentation/providers/expense_providers.dart';
import '../../../expenses/presentation/widgets/expense_capture_sheet.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../onboarding/presentation/providers/setup_providers.dart';
import '../../../savings/presentation/providers/savings_providers.dart';
import '../providers/settings_providers.dart';

class SettingsDataPage extends ConsumerWidget {
  const SettingsDataPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPageShell(
      bottomNavigation: AppBottomNav(
        selected: AppNavDestination.settings,
        onAddExpense: () => _openExpenseCapture(context, ref),
        onSelected: (destination) => _handleDestination(context, destination),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SubSettingsHeader(
            icon: Icons.storage_outlined,
            title: 'إدارة البيانات',
            subtitle: 'إجراءات واضحة بتأكيد قبل أي حذف.',
          ),
          const SizedBox(height: AppSpacing.lg),
          AppSurfaceCard(
            backgroundColor: AppColors.surface,
            child: Column(
              children: [
                _DataActionRow(
                  icon: Icons.notifications_off_outlined,
                  title: 'حذف سجل التنبيهات',
                  subtitle: 'يمسح القديم فقط ويترك المجدول الحالي.',
                  onTap: () => _confirm(
                    context,
                    title: 'حذف سجل التنبيهات؟',
                    body: 'المجدول الحالي هيفضل موجود.',
                    onConfirm: () => ref
                        .read(dataManagementRepositoryProvider)
                        .clearNotificationHistory(),
                  ),
                ),
                const Divider(height: AppSpacing.xl, color: AppColors.divider),
                _DataActionRow(
                  icon: Icons.delete_sweep_outlined,
                  title: 'حذف المصروفات',
                  subtitle: 'يمسح المصروفات المسجلة فقط.',
                  onTap: () => _confirm(
                    context,
                    title: 'حذف المصروفات؟',
                    body: 'الأرقام في الهوم هتتحسب من غير المصروفات القديمة.',
                    onConfirm: () async {
                      await ref
                          .read(dataManagementRepositoryProvider)
                          .clearExpenses();
                      ref.invalidate(dashboardControllerProvider);
                    },
                  ),
                ),
                const Divider(height: AppSpacing.xl, color: AppColors.divider),
                _DataActionRow(
                  icon: Icons.restart_alt_rounded,
                  title: 'إعادة ضبط كل البيانات',
                  subtitle: 'يمسح كل شيء ويرجع شاشة البداية.',
                  destructive: true,
                  onTap: () => _confirm(
                    context,
                    title: 'إعادة ضبط التطبيق؟',
                    body: 'سيتم حذف المرتب والمصاريف والخطة والتنبيهات.',
                    onConfirm: () async {
                      await ref
                          .read(notificationSchedulerProvider)
                          .cancelAllMasrofyNotifications();
                      await ref
                          .read(dataManagementRepositoryProvider)
                          .resetAllData();
                      ref.invalidate(setupProfileProvider);
                      ref.invalidate(savingsGoalProvider);
                      ref.invalidate(notificationPreferencesProvider);
                      ref.invalidate(expenseCategoriesProvider);
                      if (context.mounted) {
                        context.go('/onboarding');
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirm(
    BuildContext context, {
    required String title,
    required String body,
    required Future<void> Function() onConfirm,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            key: const Key('data-confirm-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await onConfirm();
    }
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

class _DataActionRow extends StatelessWidget {
  const _DataActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final tone = destructive ? AppColors.error : AppColors.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.md),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(icon, color: tone),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          Icon(Icons.chevron_left_rounded, color: tone),
        ],
      ),
    );
  }
}

class _SubSettingsHeader extends StatelessWidget {
  const _SubSettingsHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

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
          child: Icon(icon, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
