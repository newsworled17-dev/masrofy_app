import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/ui/ui.dart';
import '../../domain/setup_profile.dart';
import '../providers/setup_providers.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  static const _lastStepIndex = 2;

  final _incomeController = TextEditingController();
  final _savingTargetController = TextEditingController();
  final _plannedSavingController = TextEditingController();
  final _commitments = <_CommitmentDraft>[];

  int _stepIndex = 0;
  bool _reminderEnabled = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  bool _saving = false;
  List<String> _errors = const [];

  @override
  void initState() {
    super.initState();
    _incomeController.addListener(_refreshDraft);
    _savingTargetController.addListener(_refreshDraft);
    _plannedSavingController.addListener(_refreshDraft);
  }

  @override
  void dispose() {
    _incomeController
      ..removeListener(_refreshDraft)
      ..dispose();
    _savingTargetController
      ..removeListener(_refreshDraft)
      ..dispose();
    _plannedSavingController
      ..removeListener(_refreshDraft)
      ..dispose();
    for (final commitment in _commitments) {
      commitment.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = _buildProfile();
    final validation = ref.watch(setupValidatorProvider).validate(draft);
    final warning = validation.warning;

    return _OnboardingScaffold(
      currentStep: _stepIndex + 1,
      totalSteps: _lastStepIndex + 1,
      primaryLabel: _primaryLabel,
      primaryIcon: _stepIndex == _lastStepIndex
          ? Icons.arrow_back_rounded
          : Icons.keyboard_arrow_left_rounded,
      saving: _saving,
      canGoBack: _stepIndex > 0,
      onBack: _previousStep,
      onPrimary: _nextOrComplete,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OnboardingHeader(
            currentStep: _stepIndex + 1,
            totalSteps: _lastStepIndex + 1,
          ),
          const SizedBox(height: AppSpacing.lg),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeOutCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.04, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey(_stepIndex),
              child: _buildStep(context, draft, warning),
            ),
          ),
          if (_errors.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _ValidationBox(errors: _errors),
          ],
        ],
      ),
    );
  }

  Widget _buildStep(BuildContext context, SetupProfile draft, String? warning) {
    return switch (_stepIndex) {
      0 => _IncomeHeroStep(controller: _incomeController),
      1 => _OptionalPlanStep(
        commitments: _commitments,
        savingTargetController: _savingTargetController,
        plannedSavingController: _plannedSavingController,
        reminderEnabled: _reminderEnabled,
        reminderTime: _reminderTime,
        warning: warning,
        onAddCommitment: _addCommitment,
        onRemoveCommitment: _removeCommitment,
        onReminderChanged: (value) {
          setState(() => _reminderEnabled = value);
        },
        onPickReminderTime: _pickReminderTime,
      ),
      _ => _ReviewStep(profile: draft),
    };
  }

  String get _primaryLabel {
    return switch (_stepIndex) {
      0 => 'كمل الإعداد',
      1 => 'راجع الخطة',
      _ => 'ادخل مصروفي',
    };
  }

  void _refreshDraft() {
    if (mounted) {
      setState(() {});
    }
  }

  void _previousStep() {
    setState(() {
      _errors = const [];
      _stepIndex -= 1;
    });
  }

  Future<void> _nextOrComplete() async {
    if (_stepIndex < _lastStepIndex) {
      if (!_canLeaveCurrentStep()) {
        return;
      }

      setState(() {
        _errors = const [];
        _stepIndex += 1;
      });
      return;
    }

    await _completeSetup();
  }

  bool _canLeaveCurrentStep() {
    if (_stepIndex == 0 && _parseAmount(_incomeController.text) <= 0) {
      setState(() => _errors = const ['اكتب مرتب أكبر من صفر']);
      return false;
    }

    return true;
  }

  Future<void> _completeSetup() async {
    final profile = _buildProfile();
    final validation = ref.read(setupValidatorProvider).validate(profile);

    if (!validation.isValid) {
      setState(() => _errors = validation.errors);
      return;
    }

    setState(() {
      _saving = true;
      _errors = const [];
    });

    await ref.read(setupRepositoryProvider).saveProfile(profile);
    ref.invalidate(setupProfileProvider);
    await ref.read(setupProfileProvider.future);

    if (mounted) {
      context.go('/');
    }
  }

  void _addCommitment() {
    setState(
      () => _commitments.add(_CommitmentDraft(onChanged: _refreshDraft)),
    );
  }

  void _removeCommitment(_CommitmentDraft commitment) {
    setState(() {
      _commitments.remove(commitment);
      commitment.dispose();
    });
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
    }
  }

  SetupProfile _buildProfile() {
    final commitments = <FixedCommitment>[];
    for (final item in _commitments) {
      final amount = _parseAmount(item.amountController.text);
      if (amount <= 0) {
        continue;
      }

      final name = item.nameController.text.trim();
      commitments.add(
        FixedCommitment(
          name: name.isEmpty ? 'التزام ثابت' : name,
          amount: amount,
        ),
      );
    }

    return SetupProfile(
      monthlyIncome: _parseAmount(_incomeController.text),
      salaryCycleStartDay: 1,
      commitments: commitments,
      savingsGoalTargetAmount: _parseAmount(_savingTargetController.text),
      monthlyPlannedSaving: _parseAmount(_plannedSavingController.text),
      reminder: ReminderPreference(
        enabled: _reminderEnabled,
        minutesSinceMidnight: _reminderTime.hour * 60 + _reminderTime.minute,
      ),
    );
  }
}

class _OnboardingScaffold extends StatelessWidget {
  const _OnboardingScaffold({
    required this.child,
    required this.currentStep,
    required this.totalSteps,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.saving,
    required this.canGoBack,
    required this.onBack,
    required this.onPrimary,
  });

  final Widget child;
  final int currentStep;
  final int totalSteps;
  final String primaryLabel;
  final IconData primaryIcon;
  final bool saving;
  final bool canGoBack;
  final VoidCallback onBack;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.surface, AppColors.background],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.lg,
                    AppSpacing.page,
                    AppSpacing.xl,
                  ),
                  child: child,
                ),
              ),
              _OnboardingFooter(
                currentStep: currentStep,
                totalSteps: totalSteps,
                primaryLabel: primaryLabel,
                primaryIcon: primaryIcon,
                saving: saving,
                canGoBack: canGoBack,
                onBack: onBack,
                onPrimary: onPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingHeader extends StatelessWidget {
  const _OnboardingHeader({
    required this.currentStep,
    required this.totalSteps,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppRadii.lg),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.account_balance_wallet_outlined,
                color: AppColors.surface,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('مصروفي', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'إعداد أول خطة مالية',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            _StepCounter(currentStep: currentStep, totalSteps: totalSteps),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _StepDots(currentStep: currentStep, totalSteps: totalSteps),
      ],
    );
  }
}

class _IncomeHeroStep extends StatelessWidget {
  const _IncomeHeroStep({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final income = _parseAmount(controller.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppRadii.panel),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.18),
                blurRadius: 28,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: const Icon(
                  Icons.auto_graph_rounded,
                  color: AppColors.surface,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'خلّي مصروفك واضح من أول يوم',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: AppColors.surface,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'اكتب مرتبك، ومصروفي يحسبلك ميزانية آمنة لكل يوم. باقي التفاصيل اختيارية وتقدر تضيفها بعدين.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.surface.withValues(alpha: 0.88),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _SectionBlock(
          title: 'مرتبك الشهري كام؟',
          subtitle: 'المطلوب الوحيد الآن',
          icon: Icons.payments_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _AmountField(
                fieldKey: const Key('onboarding-income-field'),
                controller: controller,
                label: 'المرتب',
                hint: 'مثال: 15000',
              ),
              const SizedBox(height: AppSpacing.md),
              _InlineNote(
                icon: Icons.calendar_month_outlined,
                text: income > 0
                    ? 'هنبدأ دورة القبض تلقائيًا من يوم 1. تقدر تغيرها من الإعدادات.'
                    : 'محتاجين المرتب فقط عشان نفتح التطبيق بخطة حقيقية.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OptionalPlanStep extends StatelessWidget {
  const _OptionalPlanStep({
    required this.commitments,
    required this.savingTargetController,
    required this.plannedSavingController,
    required this.reminderEnabled,
    required this.reminderTime,
    required this.warning,
    required this.onAddCommitment,
    required this.onRemoveCommitment,
    required this.onReminderChanged,
    required this.onPickReminderTime,
  });

  final List<_CommitmentDraft> commitments;
  final TextEditingController savingTargetController;
  final TextEditingController plannedSavingController;
  final bool reminderEnabled;
  final TimeOfDay reminderTime;
  final String? warning;
  final VoidCallback onAddCommitment;
  final ValueChanged<_CommitmentDraft> onRemoveCommitment;
  final ValueChanged<bool> onReminderChanged;
  final VoidCallback onPickReminderTime;

  @override
  Widget build(BuildContext context) {
    final commitmentsTotal = commitments.fold<double>(
      0,
      (total, item) => total + _parseAmount(item.amountController.text),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PageIntro(
          eyebrow: 'تحسين اختياري',
          title: 'خلي الحساب أدق من غير ما نعطلك',
          body:
              'الالتزامات والتوفير والتذكير كلها اختيارية. لو مش جاهز، راجع الخطة وادخل التطبيق.',
        ),
        const SizedBox(height: AppSpacing.lg),
        _SectionBlock(
          title: 'الالتزامات الثابتة',
          subtitle: commitments.isEmpty
              ? 'غير مضافة'
              : '${commitments.length} بقيمة ${_currency(commitmentsTotal)}',
          icon: Icons.receipt_long_outlined,
          child: _CommitmentsStep(
            commitments: commitments,
            onAdd: onAddCommitment,
            onRemove: onRemoveCommitment,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _SectionBlock(
          title: 'هدف التوفير',
          subtitle: 'اختياري لتحسين ميزانية اليوم',
          icon: Icons.flag_outlined,
          child: _SavingStep(
            targetController: savingTargetController,
            plannedController: plannedSavingController,
            warning: warning,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _SectionBlock(
          title: 'التذكير اليومي',
          subtitle: reminderEnabled ? reminderTime.format(context) : 'متوقف',
          icon: Icons.notifications_none_rounded,
          child: _ReminderStep(
            enabled: reminderEnabled,
            time: reminderTime,
            onEnabledChanged: onReminderChanged,
            onPickTime: onPickReminderTime,
          ),
        ),
      ],
    );
  }
}

class _ReviewStep extends StatelessWidget {
  const _ReviewStep({required this.profile});

  final SetupProfile profile;

  @override
  Widget build(BuildContext context) {
    final commitmentsTotal = profile.commitments.fold<double>(
      0,
      (total, commitment) => total + commitment.amount,
    );
    final dailyBudget =
        ((profile.monthlyIncome -
                commitmentsTotal -
                profile.monthlyPlannedSaving)
            .clamp(0, double.infinity) /
        30);
    final hasPlanDetails =
        commitmentsTotal > 0 ||
        profile.monthlyPlannedSaving > 0 ||
        profile.savingsGoalTargetAmount > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PageIntro(
          eyebrow: 'جاهز للانطلاق',
          title: 'دي أول قراءة لخطة مصروفي',
          body:
              'بعد الدخول هتقدر تسجل مصروف بالصوت أو يدويًا، وكل الأرقام هتتحدث تلقائيًا.',
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.panel),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.07),
                blurRadius: 24,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.11),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: const Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ميزانية اليوم المتوقعة',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          hasPlanDetails
                              ? 'محسوبة بعد الالتزامات والتوفير'
                              : 'محسوبة من المرتب فقط حاليًا',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              FittedBox(
                alignment: Alignment.centerRight,
                fit: BoxFit.scaleDown,
                child: Text(
                  _currency(dailyBudget),
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: AppColors.textPrimary,
                    height: 0.92,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _ReviewMetric(
                label: 'المرتب',
                value: _currency(profile.monthlyIncome),
              ),
              _ReviewMetric(
                label: 'الالتزامات',
                value: commitmentsTotal > 0
                    ? _currency(commitmentsTotal)
                    : 'مش مضافة',
              ),
              _ReviewMetric(
                label: 'التوفير الشهري',
                value: profile.monthlyPlannedSaving > 0
                    ? _currency(profile.monthlyPlannedSaving)
                    : 'مش مضاف',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _InlineNote(
          icon: Icons.tune_rounded,
          text: 'كل الإعدادات دي تقدر تعدلها لاحقًا من الخطة والإعدادات.',
        ),
      ],
    );
  }
}

class _OnboardingFooter extends StatelessWidget {
  const _OnboardingFooter({
    required this.currentStep,
    required this.totalSteps,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.saving,
    required this.canGoBack,
    required this.onBack,
    required this.onPrimary,
  });

  final int currentStep;
  final int totalSteps;
  final String primaryLabel;
  final IconData primaryIcon;
  final bool saving;
  final bool canGoBack;
  final VoidCallback onBack;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.96),
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 22,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.md,
        ),
        child: Row(
          children: [
            if (canGoBack) ...[
              SizedBox(
                width: 104,
                child: OutlinedButton.icon(
                  onPressed: saving ? null : onBack,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('رجوع'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: FilledButton.icon(
                key: Key(
                  currentStep == totalSteps
                      ? 'onboarding-complete'
                      : 'onboarding-next',
                ),
                onPressed: saving ? null : onPrimary,
                icon: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.surface,
                        ),
                      )
                    : Icon(primaryIcon),
                label: Text(saving ? 'بنجهز الخطة' : primaryLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCounter extends StatelessWidget {
  const _StepCounter({required this.currentStep, required this.totalSteps});

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.backgroundSoft,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        '$currentStep من $totalSteps',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.currentStep, required this.totalSteps});

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 1; index <= totalSteps; index++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 7,
              decoration: BoxDecoration(
                color: index <= currentStep
                    ? AppColors.primary
                    : AppColors.backgroundSoft,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
            ),
          ),
          if (index != totalSteps) const SizedBox(width: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _PageIntro extends StatelessWidget {
  const _PageIntro({
    required this.eyebrow,
    required this.title,
    required this.body,
  });

  final String eyebrow;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(height: 1.08),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          body,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _SectionBlock extends StatelessWidget {
  const _SectionBlock({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: AppColors.surface,
      padding: const EdgeInsets.all(AppSpacing.md),
      radius: AppRadii.panel,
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
                child: Icon(icon, color: AppColors.primary, size: 21),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _CommitmentsStep extends StatelessWidget {
  const _CommitmentsStep({
    required this.commitments,
    required this.onAdd,
    required this.onRemove,
  });

  final List<_CommitmentDraft> commitments;
  final VoidCallback onAdd;
  final ValueChanged<_CommitmentDraft> onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (commitments.isEmpty)
          _InlineNote(
            icon: Icons.info_outline_rounded,
            text: 'لو مفيش دفع ثابت، سيبها فاضية وكمل عادي.',
          )
        else
          for (final commitment in commitments) ...[
            _CommitmentRow(
              commitment: commitment,
              onRemove: () => onRemove(commitment),
            ),
            if (commitment != commitments.last)
              const SizedBox(height: AppSpacing.md),
          ],
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          key: const Key('onboarding-add-commitment'),
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded),
          label: const Text('أضف التزام'),
        ),
      ],
    );
  }
}

class _CommitmentRow extends StatelessWidget {
  const _CommitmentRow({required this.commitment, required this.onRemove});

  final _CommitmentDraft commitment;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 420;
        final nameField = TextField(
          controller: commitment.nameController,
          decoration: const InputDecoration(labelText: 'الاسم'),
        );
        final amountField = _AmountField(
          controller: commitment.amountController,
          label: 'المبلغ',
          hint: '1200',
        );
        final removeButton = IconButton(
          tooltip: 'حذف',
          onPressed: onRemove,
          icon: const Icon(Icons.close_rounded),
        );

        if (narrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: nameField),
                  removeButton,
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              amountField,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: nameField),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: amountField),
            removeButton,
          ],
        );
      },
    );
  }
}

class _SavingStep extends StatelessWidget {
  const _SavingStep({
    required this.targetController,
    required this.plannedController,
    required this.warning,
  });

  final TextEditingController targetController;
  final TextEditingController plannedController;
  final String? warning;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AmountField(
          fieldKey: const Key('onboarding-saving-target-field'),
          controller: targetController,
          label: 'هدف التوفير',
          hint: 'مثال: 12000',
        ),
        const SizedBox(height: AppSpacing.md),
        _AmountField(
          fieldKey: const Key('onboarding-planned-saving-field'),
          controller: plannedController,
          label: 'توفير شهري مخطط',
          hint: 'مثال: 3000',
        ),
        if (warning != null) ...[
          const SizedBox(height: AppSpacing.md),
          _WarningBox(message: warning!),
        ],
      ],
    );
  }
}

class _ReminderStep extends StatelessWidget {
  const _ReminderStep({
    required this.enabled,
    required this.time,
    required this.onEnabledChanged,
    required this.onPickTime,
  });

  final bool enabled;
  final TimeOfDay time;
  final ValueChanged<bool> onEnabledChanged;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const Key('onboarding-reminder-toggle'),
          value: enabled,
          onChanged: onEnabledChanged,
          contentPadding: EdgeInsets.zero,
          title: const Text('تذكير يومي'),
          subtitle: const Text('هنحفظ الوقت، وتقدر تتحكم فيه من الإعدادات.'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: enabled ? onPickTime : null,
          icon: const Icon(Icons.schedule_rounded),
          label: Text('وقت التذكير ${time.format(context)}'),
        ),
      ],
    );
  }
}

class _ReviewMetric extends StatelessWidget {
  const _ReviewMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.controller,
    required this.label,
    required this.hint,
    this.fieldKey,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹.,]')),
      ],
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }
}

class _InlineNote extends StatelessWidget {
  const _InlineNote({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.backgroundSoft,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ValidationBox extends StatelessWidget {
  const _ValidationBox({required this.errors});

  final List<String> errors;

  @override
  Widget build(BuildContext context) {
    return _MessageBox(
      color: AppColors.error,
      icon: Icons.error_outline_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final error in errors)
            Text(error, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _WarningBox extends StatelessWidget {
  const _WarningBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return _MessageBox(
      color: AppColors.secondary,
      icon: Icons.info_outline_rounded,
      child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({
    required this.color,
    required this.icon,
    required this.child,
  });

  final Color color;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _CommitmentDraft {
  _CommitmentDraft({required VoidCallback onChanged}) : _onChanged = onChanged {
    nameController.addListener(_onChanged);
    amountController.addListener(_onChanged);
  }

  final VoidCallback _onChanged;
  final nameController = TextEditingController();
  final amountController = TextEditingController();

  void dispose() {
    nameController
      ..removeListener(_onChanged)
      ..dispose();
    amountController
      ..removeListener(_onChanged)
      ..dispose();
  }
}

double _parseAmount(String input) {
  final normalized = input
      .replaceAll('٠', '0')
      .replaceAll('١', '1')
      .replaceAll('٢', '2')
      .replaceAll('٣', '3')
      .replaceAll('٤', '4')
      .replaceAll('٥', '5')
      .replaceAll('٦', '6')
      .replaceAll('٧', '7')
      .replaceAll('٨', '8')
      .replaceAll('٩', '9')
      .replaceAll('۰', '0')
      .replaceAll('۱', '1')
      .replaceAll('۲', '2')
      .replaceAll('۳', '3')
      .replaceAll('۴', '4')
      .replaceAll('۵', '5')
      .replaceAll('۶', '6')
      .replaceAll('۷', '7')
      .replaceAll('۸', '8')
      .replaceAll('۹', '9')
      .replaceAll(',', '');

  return double.tryParse(normalized) ?? 0;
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
