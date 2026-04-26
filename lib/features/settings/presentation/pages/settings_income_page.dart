import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/ui/ui.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../expenses/presentation/providers/expense_providers.dart';
import '../../../expenses/presentation/widgets/expense_capture_sheet.dart';
import '../../../onboarding/domain/salary_cycle.dart';
import '../../../onboarding/domain/setup_profile.dart';
import '../../../onboarding/presentation/providers/setup_providers.dart';

class SettingsIncomePage extends ConsumerStatefulWidget {
  const SettingsIncomePage({super.key});

  @override
  ConsumerState<SettingsIncomePage> createState() => _SettingsIncomePageState();
}

class _SettingsIncomePageState extends ConsumerState<SettingsIncomePage> {
  final _formKey = GlobalKey<FormState>();
  final _incomeController = TextEditingController();
  final _monthlyDayController = TextEditingController();
  SalaryCycleType _type = SalaryCycleType.monthly;
  DateTime _anchorDate = DateTime.now();
  bool _initialized = false;

  @override
  void dispose() {
    _incomeController.dispose();
    _monthlyDayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(setupProfileProvider).whenOrNull(data: (p) => p);
    if (profile != null && !_initialized) {
      _initialized = true;
      _incomeController.text = _formatAmountInput(profile.monthlyIncome);
      _monthlyDayController.text = profile.salaryCycle.monthlyStartDay
          .toString();
      _type = profile.salaryCycle.type;
      _anchorDate = profile.salaryCycle.anchorDate;
    }

    return AppPageShell(
      bottomNavigation: AppBottomNav(
        selected: AppNavDestination.settings,
        onAddExpense: () => _openExpenseCapture(context),
        onSelected: _handleDestination,
      ),
      child: profile == null
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SubSettingsHeader(
                    icon: Icons.payments_outlined,
                    title: 'المرتب ودورة القبض',
                    subtitle: 'أي تعديل هنا يعيد حساب ميزانية اليوم فورًا.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppSurfaceCard(
                    backgroundColor: AppColors.surface,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          key: const Key('income-amount-field'),
                          controller: _incomeController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9٠-٩۰-۹.,٫]'),
                            ),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'مبلغ القبض',
                            suffixText: 'جنيه',
                          ),
                          validator: (value) {
                            final amount = _parseAmountInput(value ?? '');
                            if (amount == null || amount <= 0) {
                              return 'اكتب مبلغ أكبر من صفر';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'نمط القبض',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            _CycleChip(
                              label: 'شهري',
                              selected: _type == SalaryCycleType.monthly,
                              onSelected: () => setState(
                                () => _type = SalaryCycleType.monthly,
                              ),
                            ),
                            _CycleChip(
                              label: 'نصف شهري',
                              selected: _type == SalaryCycleType.biweekly,
                              onSelected: () => setState(
                                () => _type = SalaryCycleType.biweekly,
                              ),
                            ),
                            _CycleChip(
                              label: 'أسبوعي',
                              selected: _type == SalaryCycleType.weekly,
                              onSelected: () => setState(
                                () => _type = SalaryCycleType.weekly,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        if (_type == SalaryCycleType.monthly)
                          TextFormField(
                            key: const Key('income-monthly-day-field'),
                            controller: _monthlyDayController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'يوم بداية دورة القبض',
                            ),
                            validator: (value) {
                              final day = int.tryParse(value ?? '');
                              if (day == null || day < 1 || day > 31) {
                                return 'اكتب يوم من 1 إلى 31';
                              }
                              return null;
                            },
                          )
                        else
                          OutlinedButton.icon(
                            key: const Key('income-anchor-date-button'),
                            onPressed: _pickAnchorDate,
                            icon: const Icon(Icons.calendar_month_outlined),
                            label: Text(
                              'بداية الدورة: ${_dateLabel(_anchorDate)}',
                            ),
                          ),
                        const SizedBox(height: AppSpacing.lg),
                        FilledButton.icon(
                          key: const Key('income-save-button'),
                          onPressed: () => _save(profile),
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('حفظ'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _pickAnchorDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _anchorDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _anchorDate = picked);
    }
  }

  Future<void> _save(SetupProfile profile) async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      return;
    }

    final cycle = switch (_type) {
      SalaryCycleType.monthly => SalaryCyclePreference.monthly(
        startDay: int.parse(_monthlyDayController.text),
      ),
      SalaryCycleType.biweekly => SalaryCyclePreference.biweekly(
        anchorDate: _anchorDate,
      ),
      SalaryCycleType.weekly => SalaryCyclePreference.weekly(
        anchorDate: _anchorDate,
      ),
    };

    await ref
        .read(setupRepositoryProvider)
        .saveProfile(
          profile.copyWith(
            monthlyIncome: _parseAmountInput(_incomeController.text),
            salaryCycle: cycle,
          ),
        );
    ref.invalidate(setupProfileProvider);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حفظ إعدادات القبض')));
    }
  }

  Future<void> _openExpenseCapture(BuildContext context) {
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

  void _handleDestination(AppNavDestination destination) {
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

class _CycleChip extends StatelessWidget {
  const _CycleChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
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
