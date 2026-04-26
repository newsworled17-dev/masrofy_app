import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/ui/ui.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../expenses/domain/expense_category.dart';
import '../../../expenses/presentation/providers/expense_providers.dart';
import '../../../expenses/presentation/widgets/expense_capture_sheet.dart';

class SettingsCategoriesPage extends ConsumerWidget {
  const SettingsCategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(expenseCategoriesProvider);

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
            icon: Icons.category_outlined,
            title: 'الفئات',
            subtitle: 'اختار الفئات اللي تظهر في إضافة المصروف.',
          ),
          const SizedBox(height: AppSpacing.lg),
          AppSurfaceCard(
            backgroundColor: AppColors.surface,
            child: categories.when(
              data: (items) => _CategoryList(
                categories: items,
                onAdd: () => _openCategoryEditor(context, ref),
                onEdit: (category) =>
                    _openCategoryEditor(context, ref, category: category),
                onToggle: (category) => ref
                    .read(expenseCategoryRepositoryProvider)
                    .disableCategory(category.id, disabled: category.isEnabled),
                onDelete: (category) =>
                    _deleteCustomCategory(context, ref, category),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Text('حصلت مشكلة في تحميل الفئات'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openCategoryEditor(
    BuildContext context,
    WidgetRef ref, {
    ExpenseCategory? category,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: _CategoryEditor(
            initialCategory: category,
            onSave: (name) async {
              final repository = ref.read(expenseCategoryRepositoryProvider);
              if (category == null) {
                await repository.saveCategory(
                  ExpenseCategory(
                    id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
                    name: name,
                    isDefault: false,
                    isEnabled: true,
                  ),
                );
              } else {
                await repository.renameCategory(category.id, name);
              }
              ref.invalidate(expenseCategoriesProvider);
            },
          ),
        );
      },
    );
  }

  Future<void> _deleteCustomCategory(
    BuildContext context,
    WidgetRef ref,
    ExpenseCategory category,
  ) async {
    if (category.isDefault) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الفئة؟'),
        content: const Text('الفئة هتختفي من الاختيارات الجديدة فقط.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            key: const Key('category-delete-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(expenseCategoryRepositoryProvider)
          .deleteCustomCategory(category.id);
      ref.invalidate(expenseCategoriesProvider);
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

class _CategoryList extends StatelessWidget {
  const _CategoryList({
    required this.categories,
    required this.onAdd,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  final List<ExpenseCategory> categories;
  final VoidCallback onAdd;
  final ValueChanged<ExpenseCategory> onEdit;
  final ValueChanged<ExpenseCategory> onToggle;
  final ValueChanged<ExpenseCategory> onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'فئات المصروف',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton.icon(
              key: const Key('open-category-editor'),
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        for (final category in categories) ...[
          _CategoryRow(
            category: category,
            onEdit: () => onEdit(category),
            onToggle: () => onToggle(category),
            onDelete: () => onDelete(category),
          ),
          if (category != categories.last)
            const Divider(height: AppSpacing.lg, color: AppColors.divider),
        ],
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  final ExpenseCategory category;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                category.name,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                category.isDefault ? 'فئة افتراضية' : 'فئة مخصصة',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        Switch(
          key: Key('category-toggle-${category.id}'),
          value: category.isEnabled,
          onChanged: (_) => onToggle(),
        ),
        IconButton(
          key: Key('category-edit-${category.id}'),
          tooltip: 'تعديل الفئة',
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined),
        ),
        if (!category.isDefault)
          IconButton(
            key: Key('category-delete-${category.id}'),
            tooltip: 'حذف الفئة',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
      ],
    );
  }
}

class _CategoryEditor extends StatefulWidget {
  const _CategoryEditor({required this.onSave, this.initialCategory});

  final ExpenseCategory? initialCategory;
  final Future<void> Function(String name) onSave;

  @override
  State<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends State<_CategoryEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialCategory?.name ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.initialCategory == null
                        ? 'إضافة فئة'
                        : 'تعديل الفئة',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    key: const Key('category-name-field'),
                    controller: _controller,
                    decoration: const InputDecoration(labelText: 'اسم الفئة'),
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'اكتب اسم الفئة';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    key: const Key('category-save-button'),
                    onPressed: _save,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('حفظ'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      return;
    }
    await widget.onSave(_controller.text.trim());
    if (mounted) {
      Navigator.of(context).pop();
    }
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
