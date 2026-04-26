import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/ui/ui.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../expenses/presentation/providers/expense_providers.dart';
import '../../../expenses/presentation/widgets/expense_capture_sheet.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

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
          const _SettingsHeader(),
          const SizedBox(height: AppSpacing.lg),
          _SettingsSectionLink(
            icon: Icons.payments_outlined,
            title: 'المرتب ودورة القبض',
            subtitle: 'غير مبلغ القبض ونمط الدورة الشهرية أو الأسبوعية.',
            onTap: () => context.go('/settings/income'),
          ),
          const SizedBox(height: AppSpacing.md),
          _SettingsSectionLink(
            icon: Icons.category_outlined,
            title: 'الفئات',
            subtitle: 'أضف فئات أو أوقف ظهور فئات لا تستخدمها.',
            onTap: () => context.go('/settings/categories'),
          ),
          const SizedBox(height: AppSpacing.md),
          _SettingsSectionLink(
            icon: Icons.notifications_none_rounded,
            title: 'التنبيهات',
            subtitle: 'الجدولة، الصلاحية، وسجل التنبيهات القديمة.',
            onTap: () => context.go('/settings/notifications'),
          ),
          const SizedBox(height: AppSpacing.md),
          _SettingsSectionLink(
            icon: Icons.storage_outlined,
            title: 'إدارة البيانات',
            subtitle: 'حذف المصروفات أو إعادة ضبط التطبيق بتأكيد واضح.',
            onTap: () => context.go('/settings/data'),
          ),
        ],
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
        context.go('/');
        return;
      case AppNavDestination.insights:
        context.go('/insights');
        return;
      case AppNavDestination.plan:
        context.go('/savings');
        return;
      case AppNavDestination.settings:
        return;
    }
  }
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader();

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
          child: const Icon(Icons.settings_outlined, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الإعدادات', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'تحكم في الخطة والبيانات من مكان واحد.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsSectionLink extends StatelessWidget {
  const _SettingsSectionLink({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: AppColors.surface,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.card),
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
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
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
