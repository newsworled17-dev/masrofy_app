import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/ui/ui.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../expenses/presentation/providers/expense_providers.dart';
import '../../../expenses/presentation/widgets/expense_capture_sheet.dart';
import '../../../onboarding/domain/setup_profile.dart';
import '../../../onboarding/presentation/providers/setup_providers.dart';
import '../../domain/savings_goal.dart';
import '../../domain/savings_plan_engine.dart';
import '../providers/savings_providers.dart';

class SavingsPage extends ConsumerWidget {
  const SavingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(savingsGoalProvider);
    final snapshot = ref.watch(dashboardSnapshotProvider);
    final profile = ref
        .watch(setupProfileProvider)
        .whenOrNull(data: (profile) => profile);
    final summary = goal == null || snapshot == null
        ? null
        : ref
              .watch(savingsPlanEngineProvider)
              .calculate(
                goal: goal,
                monthlyIncome: snapshot.monthlyIncome,
                fixedCommitments: snapshot.fixedCommitments,
                spentSoFar: snapshot.spentSoFar,
                daysRemaining: snapshot.daysRemaining,
                now: DateTime.now(),
              );

    return AppPageShell(
      bottomNavigation: AppBottomNav(
        selected: AppNavDestination.plan,
        onAddExpense: () => _openExpenseCapture(context, ref),
        onSelected: (destination) => _handleDestination(context, destination),
      ),
      child: _PlanContent(
        goal: goal,
        summary: summary,
        commitments: profile?.commitments ?? const [],
        commitmentsTotal:
            profile?.fixedCommitmentsTotal ?? snapshot?.fixedCommitments ?? 0,
        onEditGoal: () => _openGoalEditor(context, ref, goal: goal),
        onAddCommitment: () => _openCommitmentEditor(context, ref),
        onEditCommitment: (index, commitment) => _openCommitmentEditor(
          context,
          ref,
          index: index,
          commitment: commitment,
        ),
        onDeleteCommitment: (index) =>
            _confirmDeleteCommitment(context, ref, index),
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
        return;
      case AppNavDestination.settings:
        context.go('/settings');
        return;
    }
  }

  Future<void> _openGoalEditor(
    BuildContext context,
    WidgetRef ref, {
    SavingsGoal? goal,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: _SavingsGoalEditor(
            initialGoal: goal,
            onSave: (updatedGoal) async {
              await ref
                  .read(savingsGoalRepositoryProvider)
                  .saveGoal(updatedGoal);
            },
          ),
        );
      },
    );
  }

  Future<void> _openCommitmentEditor(
    BuildContext context,
    WidgetRef ref, {
    int? index,
    FixedCommitment? commitment,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: _CommitmentEditor(
            initialCommitment: commitment,
            onSave: (updatedCommitment) async {
              final repository = ref.read(setupRepositoryProvider);
              final profile = await repository.loadProfile();
              if (profile == null) {
                return;
              }

              final commitments = [...profile.commitments];
              if (index == null || index >= commitments.length) {
                commitments.add(updatedCommitment);
              } else {
                commitments[index] = updatedCommitment;
              }

              await repository.saveProfile(
                profile.copyWith(commitments: commitments),
              );
              ref.invalidate(setupProfileProvider);
            },
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteCommitment(
    BuildContext context,
    WidgetRef ref,
    int index,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('حذف الالتزام؟'),
          content: const Text('هيتخصم من حساب الخطة بعد الحذف مباشرة.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              key: const Key('commitment-delete-confirm'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    final repository = ref.read(setupRepositoryProvider);
    final profile = await repository.loadProfile();
    if (profile == null || index >= profile.commitments.length) {
      return;
    }

    final commitments = [...profile.commitments]..removeAt(index);
    await repository.saveProfile(profile.copyWith(commitments: commitments));
    ref.invalidate(setupProfileProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حذف الالتزام')));
    }
  }
}

class _PlanContent extends StatelessWidget {
  const _PlanContent({
    required this.goal,
    required this.summary,
    required this.commitments,
    required this.commitmentsTotal,
    required this.onEditGoal,
    required this.onAddCommitment,
    required this.onEditCommitment,
    required this.onDeleteCommitment,
  });

  final SavingsGoal? goal;
  final SavingsGoalSummary? summary;
  final List<FixedCommitment> commitments;
  final double commitmentsTotal;
  final VoidCallback onEditGoal;
  final VoidCallback onAddCommitment;
  final void Function(int index, FixedCommitment commitment) onEditCommitment;
  final ValueChanged<int> onDeleteCommitment;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PlanHeader(),
        const SizedBox(height: AppSpacing.lg),
        if (goal == null || summary == null)
          _EmptySavingsGoalPanel(onEdit: onEditGoal)
        else
          _SavingsGoalPanel(goal: goal!, summary: summary!, onEdit: onEditGoal),
        const SizedBox(height: AppSpacing.lg),
        _CommitmentsPanel(
          commitments: commitments,
          total: commitmentsTotal,
          onAdd: onAddCommitment,
          onEdit: onEditCommitment,
          onDelete: onDeleteCommitment,
        ),
      ],
    );
  }
}

class _PlanHeader extends StatelessWidget {
  const _PlanHeader();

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
          child: const Icon(Icons.flag_outlined, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الخطة', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'هدف التوفير والالتزامات اللي بتحدد ميزانية اليوم.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SavingsGoalPanel extends StatelessWidget {
  const _SavingsGoalPanel({
    required this.goal,
    required this.summary,
    required this.onEdit,
  });

  final SavingsGoal goal;
  final SavingsGoalSummary summary;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final tone = _toneForStatus(summary.status);

    return Container(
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
                  'هدف التوفير • ${summary.statusLabel}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: tone.color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'تعديل هدف التوفير',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'فاضل كام على الهدف',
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
              _currency(summary.remainingAmount),
              maxLines: 1,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: AppColors.textPrimary,
                height: 0.96,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppBudgetMeter(
            label: 'تقدم الهدف',
            percentLabel:
                'وفرت ${_formatAmount(goal.currentSavedAmount)} من ${_currency(goal.targetAmount)}',
            progress: summary.progress,
            color: tone.color,
          ),
          const SizedBox(height: AppSpacing.lg),
          _FactRow(
            label: 'التوفير الشهري المخطط',
            value: _currency(goal.monthlyPlannedSaving),
          ),
          const Divider(height: AppSpacing.lg, color: AppColors.divider),
          _FactRow(
            label: 'تأثيره على ميزانية اليوم',
            value: _currency(summary.dailyBudgetImpact),
          ),
          const Divider(height: AppSpacing.lg, color: AppColors.divider),
          _FactRow(
            label: 'الوصول المتوقع',
            value: summary.forecastDate == null
                ? 'حدد توفير شهري'
                : _dateLabel(summary.forecastDate!),
          ),
          if (summary.monthlyGap > 0) ...[
            const Divider(height: AppSpacing.lg, color: AppColors.divider),
            _FactRow(
              label: 'ناقص شهريًا للميعاد',
              value: _currency(summary.monthlyGap),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptySavingsGoalPanel extends StatelessWidget {
  const _EmptySavingsGoalPanel({required this.onEdit});

  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: AppColors.surface,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: const Icon(Icons.flag_outlined, color: AppColors.info),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'حدد هدف التوفير',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'الهدف اختياري، لكنه يخلي ميزانية اليوم أدق.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          TextButton.icon(
            key: const Key('open-savings-editor'),
            onPressed: onEdit,
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}

class _CommitmentsPanel extends StatelessWidget {
  const _CommitmentsPanel({
    required this.commitments,
    required this.total,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<FixedCommitment> commitments;
  final double total;
  final VoidCallback onAdd;
  final void Function(int index, FixedCommitment commitment) onEdit;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    final hasCommitments = commitments.isNotEmpty && total > 0;

    return AppSurfaceCard(
      backgroundColor: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الالتزامات الثابتة',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      hasCommitments
                          ? '${commitments.length} التزام • ${_currency(total)} شهريًا'
                          : 'أضف الإيجار أو الاشتراكات لو موجودة.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('open-commitment-editor'),
                tooltip: 'إضافة التزام',
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          if (commitments.isEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'لسه مفيش التزامات ثابتة.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ] else ...[
            const Divider(height: AppSpacing.xl, color: AppColors.divider),
            for (var index = 0; index < commitments.length; index++) ...[
              _CommitmentRow(
                index: index,
                commitment: commitments[index],
                onEdit: () => onEdit(index, commitments[index]),
                onDelete: () => onDelete(index),
              ),
              if (index != commitments.length - 1)
                const Divider(height: AppSpacing.lg, color: AppColors.divider),
            ],
          ],
        ],
      ),
    );
  }
}

class _CommitmentRow extends StatelessWidget {
  const _CommitmentRow({
    required this.index,
    required this.commitment,
    required this.onEdit,
    required this.onDelete,
  });

  final int index;
  final FixedCommitment commitment;
  final VoidCallback onEdit;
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
                commitment.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                _currency(commitment.amount),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        IconButton(
          key: Key('edit-commitment-$index'),
          tooltip: 'تعديل الالتزام',
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          key: Key('delete-commitment-$index'),
          tooltip: 'حذف الالتزام',
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
      ],
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        const SizedBox(width: AppSpacing.md),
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

class _SavingsGoalEditor extends StatefulWidget {
  const _SavingsGoalEditor({required this.onSave, this.initialGoal});

  final SavingsGoal? initialGoal;
  final Future<void> Function(SavingsGoal goal) onSave;

  @override
  State<_SavingsGoalEditor> createState() => _SavingsGoalEditorState();
}

class _SavingsGoalEditorState extends State<_SavingsGoalEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _targetController;
  late final TextEditingController _currentController;
  late final TextEditingController _monthlyController;
  DateTime? _targetDate;

  @override
  void initState() {
    super.initState();
    final goal = widget.initialGoal;
    _targetController = TextEditingController(
      text: goal == null ? '' : _formatAmountInput(goal.targetAmount),
    );
    _currentController = TextEditingController(
      text: goal == null ? '' : _formatAmountInput(goal.currentSavedAmount),
    );
    _monthlyController = TextEditingController(
      text: goal == null ? '' : _formatAmountInput(goal.monthlyPlannedSaving),
    );
    _targetDate = goal?.targetDate;
  }

  @override
  void dispose() {
    _targetController.dispose();
    _currentController.dispose();
    _monthlyController.dispose();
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
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SheetHandle(),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'هدف التوفير',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'الهدف والرصيد الحالي يدويين، والتوفير الشهري يدخل في حساب ميزانية اليوم.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _MoneyField(
                    key: const Key('savings-target-field'),
                    controller: _targetController,
                    label: 'مبلغ الهدف',
                    validator: (value) {
                      final amount = _parseAmountInput(value ?? '');
                      if (amount == null || amount <= 0) {
                        return 'اكتب هدف أكبر من صفر';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _MoneyField(
                    key: const Key('savings-current-field'),
                    controller: _currentController,
                    label: 'الموفر حاليًا',
                    validator: (value) {
                      final amount = _parseAmountInput(value ?? '');
                      final target = _parseAmountInput(_targetController.text);
                      if (amount == null || amount < 0) {
                        return 'اكتب رقم صحيح';
                      }
                      if (target != null && amount > target) {
                        return 'المدخر الحالي أكبر من الهدف';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _MoneyField(
                    key: const Key('savings-monthly-field'),
                    controller: _monthlyController,
                    label: 'التوفير الشهري المخطط',
                    validator: (value) {
                      final amount = _parseAmountInput(value ?? '');
                      if (amount == null || amount < 0) {
                        return 'اكتب رقم صحيح';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: _pickTargetDate,
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(
                      _targetDate == null
                          ? 'تاريخ مستهدف اختياري'
                          : 'الوصول في ${_dateLabel(_targetDate!)}',
                    ),
                  ),
                  if (_targetDate != null)
                    TextButton(
                      onPressed: () => setState(() => _targetDate = null),
                      child: const Text('مسح التاريخ المستهدف'),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    key: const Key('savings-save-button'),
                    onPressed: _save,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('حفظ الهدف'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickTargetDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? DateTime(now.year, now.month + 6, now.day),
      firstDate: now,
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null && mounted) {
      setState(() => _targetDate = picked);
    }
  }

  Future<void> _save() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      return;
    }

    final goal = SavingsGoal(
      targetAmount: _parseAmountInput(_targetController.text)!,
      currentSavedAmount: _parseAmountInput(_currentController.text) ?? 0,
      monthlyPlannedSaving: _parseAmountInput(_monthlyController.text) ?? 0,
      startDate: widget.initialGoal?.startDate ?? DateTime.now(),
      targetDate: _targetDate,
    );

    await widget.onSave(goal);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حفظ هدف التوفير')));
      Navigator.of(context).pop();
    }
  }
}

class _CommitmentEditor extends StatefulWidget {
  const _CommitmentEditor({required this.onSave, this.initialCommitment});

  final FixedCommitment? initialCommitment;
  final Future<void> Function(FixedCommitment commitment) onSave;

  @override
  State<_CommitmentEditor> createState() => _CommitmentEditorState();
}

class _CommitmentEditorState extends State<_CommitmentEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    final commitment = widget.initialCommitment;
    _nameController = TextEditingController(text: commitment?.name ?? '');
    _amountController = TextEditingController(
      text: commitment == null ? '' : _formatAmountInput(commitment.amount),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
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
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SheetHandle(),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    widget.initialCommitment == null
                        ? 'إضافة التزام'
                        : 'تعديل الالتزام',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'الالتزام الشهري بيتخصم من الخطة قبل حساب ميزانية اليوم.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    key: const Key('commitment-name-field'),
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'اسم الالتزام',
                    ),
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'اكتب اسم الالتزام';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _MoneyField(
                    key: const Key('commitment-amount-field'),
                    controller: _amountController,
                    label: 'المبلغ الشهري',
                    validator: (value) {
                      final amount = _parseAmountInput(value ?? '');
                      if (amount == null || amount <= 0) {
                        return 'اكتب مبلغ أكبر من صفر';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    key: const Key('commitment-save-button'),
                    onPressed: _save,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('حفظ الالتزام'),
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

    await widget.onSave(
      FixedCommitment(
        name: _nameController.text.trim(),
        amount: _parseAmountInput(_amountController.text)!,
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حفظ الالتزام')));
      Navigator.of(context).pop();
    }
  }
}

class _MoneyField extends StatelessWidget {
  const _MoneyField({
    required this.controller,
    required this.label,
    required this.validator,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹.,٫]')),
      ],
      decoration: InputDecoration(labelText: label, suffixText: 'جنيه'),
      validator: validator,
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 42,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.outlineVariant,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _SavingsTone {
  const _SavingsTone({
    required this.color,
    required this.surface,
    required this.icon,
  });

  final Color color;
  final Color surface;
  final IconData icon;
}

_SavingsTone _toneForStatus(SavingsGoalStatus status) {
  return switch (status) {
    SavingsGoalStatus.excellent => _SavingsTone(
      color: AppColors.primary,
      surface: AppColors.primary.withValues(alpha: 0.07),
      icon: Icons.check_circle_outline_rounded,
    ),
    SavingsGoalStatus.needsAttention => _SavingsTone(
      color: AppColors.secondary,
      surface: AppColors.secondary.withValues(alpha: 0.08),
      icon: Icons.timelapse_rounded,
    ),
    SavingsGoalStatus.unrealistic => _SavingsTone(
      color: AppColors.error,
      surface: AppColors.error.withValues(alpha: 0.07),
      icon: Icons.priority_high_rounded,
    ),
  };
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

String _formatAmountInput(double amount) {
  if (amount == amount.roundToDouble()) {
    return amount.round().toString();
  }
  return amount.toStringAsFixed(2);
}

double? _parseAmountInput(String value) {
  final normalized = value
      .replaceAll('٫', '.')
      .replaceAll(',', '.')
      .replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (match) {
        const digits = {
          '٠': '0',
          '١': '1',
          '٢': '2',
          '٣': '3',
          '٤': '4',
          '٥': '5',
          '٦': '6',
          '٧': '7',
          '٨': '8',
          '٩': '9',
          '۰': '0',
          '۱': '1',
          '۲': '2',
          '۳': '3',
          '۴': '4',
          '۵': '5',
          '۶': '6',
          '۷': '7',
          '۸': '8',
          '۹': '9',
        };
        return digits[match.group(0)]!;
      });
  return double.tryParse(normalized);
}

String _dateLabel(DateTime date) {
  return '${date.day}/${date.month}/${date.year}';
}
