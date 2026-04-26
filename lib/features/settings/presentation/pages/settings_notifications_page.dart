import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/ui/ui.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../expenses/presentation/providers/expense_providers.dart';
import '../../../expenses/presentation/widgets/expense_capture_sheet.dart';
import '../../../notifications/domain/notification_preferences.dart';
import '../../../notifications/domain/notification_record.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';

class SettingsNotificationsPage extends ConsumerStatefulWidget {
  const SettingsNotificationsPage({super.key});

  @override
  ConsumerState<SettingsNotificationsPage> createState() =>
      _SettingsNotificationsPageState();
}

class _SettingsNotificationsPageState
    extends ConsumerState<SettingsNotificationsPage> {
  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(
        () => ref
            .read(notificationControllerProvider)
            .reconcileNotificationRecords(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final preferences = ref.watch(notificationPreferencesProvider);
    final permission = ref.watch(notificationPermissionProvider);
    final scheduled = ref.watch(scheduledNotificationsProvider);
    final history = ref.watch(notificationHistoryProvider);

    return AppPageShell(
      bottomNavigation: AppBottomNav(
        selected: AppNavDestination.settings,
        onAddExpense: () => _openExpenseCapture(context, ref),
        onSelected: (destination) => _handleDestination(context, destination),
      ),
      child: preferences.when(
        data: (value) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SubSettingsHeader(
              icon: Icons.notifications_none_rounded,
              title: 'التنبيهات',
              subtitle: 'المجدولة وسجل ما وصل قبل كده.',
            ),
            const SizedBox(height: AppSpacing.lg),
            _NotificationControls(
              preferences: value,
              permissionStatus:
                  permission.asData?.value ??
                  NotificationPermissionStatus.unknown,
              onRequestPermission: () => _requestPermission(context, ref),
              onDailyChanged: (enabled) =>
                  _setDailyReminderEnabled(context, ref, enabled),
              onTimeChanged: () => _pickReminderTime(context, ref, value),
              onWarningChanged: (enabled) =>
                  _setBudgetWarningEnabled(context, ref, enabled),
            ),
            const SizedBox(height: AppSpacing.lg),
            _ScheduledPanel(
              preferences: value,
              permissionStatus:
                  permission.asData?.value ??
                  NotificationPermissionStatus.unknown,
              scheduled:
                  scheduled.whenOrNull(data: (items) => items) ?? const [],
            ),
            const SizedBox(height: AppSpacing.lg),
            _HistoryPanel(
              records: history.whenOrNull(data: (items) => items) ?? const [],
              onClear: () => _clearHistory(context, ref),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Text('حصلت مشكلة في تحميل التنبيهات'),
      ),
    );
  }

  Future<void> _requestPermission(BuildContext context, WidgetRef ref) async {
    final status = await ref
        .read(notificationControllerProvider)
        .requestPermission();
    if (context.mounted) {
      _showPermissionMessage(context, status);
    }
  }

  Future<void> _setDailyReminderEnabled(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    final status = await ref
        .read(notificationControllerProvider)
        .setDailyReminderEnabled(enabled);
    if (context.mounted && enabled) {
      _showPermissionMessage(context, status);
    }
  }

  Future<void> _setBudgetWarningEnabled(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    final status = await ref
        .read(notificationControllerProvider)
        .setBudgetWarningEnabled(enabled);
    if (context.mounted && enabled) {
      _showPermissionMessage(context, status);
    }
  }

  Future<void> _pickReminderTime(
    BuildContext context,
    WidgetRef ref,
    NotificationPreferences preferences,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _timeFromMinutes(
        preferences.dailyReminderMinutesSinceMidnight,
      ),
    );
    if (picked == null) {
      return;
    }

    await ref
        .read(notificationControllerProvider)
        .setDailyReminderTime(picked.hour * 60 + picked.minute);
  }

  Future<void> _clearHistory(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('مسح سجل التنبيهات؟'),
        content: const Text('المجدول الحالي هيفضل موجود.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            key: const Key('notification-history-clear-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('مسح'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(notificationControllerProvider).clearNotificationHistory();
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

  void _showPermissionMessage(
    BuildContext context,
    NotificationPermissionStatus status,
  ) {
    final message = switch (status) {
      NotificationPermissionStatus.granted => 'التنبيهات جاهزة',
      NotificationPermissionStatus.denied =>
        'صلاحية التنبيهات مرفوضة. افتحها من إعدادات الجهاز.',
      NotificationPermissionStatus.unsupported =>
        'التنبيهات المحلية غير مدعومة على المنصة الحالية.',
      NotificationPermissionStatus.unknown => 'لم نقدر نحدد حالة الصلاحية.',
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _NotificationControls extends StatelessWidget {
  const _NotificationControls({
    required this.preferences,
    required this.permissionStatus,
    required this.onRequestPermission,
    required this.onDailyChanged,
    required this.onTimeChanged,
    required this.onWarningChanged,
  });

  final NotificationPreferences preferences;
  final NotificationPermissionStatus permissionStatus;
  final VoidCallback onRequestPermission;
  final ValueChanged<bool> onDailyChanged;
  final VoidCallback onTimeChanged;
  final ValueChanged<bool> onWarningChanged;

  @override
  Widget build(BuildContext context) {
    final unsupported =
        permissionStatus == NotificationPermissionStatus.unsupported;

    return AppSurfaceCard(
      backgroundColor: AppColors.surface,
      child: Column(
        children: [
          _PermissionBanner(
            status: permissionStatus,
            onRequestPermission: onRequestPermission,
          ),
          const Divider(height: AppSpacing.xl, color: AppColors.divider),
          SwitchListTile(
            key: const Key('notification-daily-toggle'),
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.notifications_active_outlined),
            title: const Text('تذكير تسجيل المصروف'),
            subtitle: const Text('تنبيه يومي مختصر في الوقت اللي تختاره.'),
            value: preferences.dailyReminderEnabled,
            onChanged: unsupported ? null : onDailyChanged,
          ),
          const Divider(height: AppSpacing.xl, color: AppColors.divider),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule_outlined),
            title: const Text('وقت التذكير'),
            subtitle: Text(
              _formatTime(preferences.dailyReminderMinutesSinceMidnight),
            ),
            trailing: IconButton(
              key: const Key('notification-time-button'),
              tooltip: 'تعديل الوقت',
              onPressed: unsupported ? null : onTimeChanged,
              icon: const Icon(Icons.edit_outlined),
            ),
          ),
          const Divider(height: AppSpacing.xl, color: AppColors.divider),
          SwitchListTile(
            key: const Key('notification-warning-toggle'),
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.warning_amber_rounded),
            title: const Text('تحذير ميزانية اليوم'),
            subtitle: const Text('تنبيه واحد فقط لو الصرف قرب من الحد الآمن.'),
            value: preferences.budgetWarningEnabled,
            onChanged: unsupported ? null : onWarningChanged,
          ),
        ],
      ),
    );
  }
}

class _ScheduledPanel extends StatelessWidget {
  const _ScheduledPanel({
    required this.preferences,
    required this.permissionStatus,
    required this.scheduled,
  });

  final NotificationPreferences preferences;
  final NotificationPermissionStatus permissionStatus;
  final List<NotificationRecord> scheduled;

  @override
  Widget build(BuildContext context) {
    final unsupported =
        permissionStatus == NotificationPermissionStatus.unsupported;
    NotificationRecord? daily;
    for (final record in scheduled) {
      if (record.isScheduled) {
        daily = record;
        break;
      }
    }

    return AppSurfaceCard(
      backgroundColor: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('المجدولة', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          _NotificationRow(
            title: 'سجل مصروف اليوم',
            body: 'دقيقة واحدة تكفي عشان الخطة تفضل محسوبة صح.',
            meta: unsupported
                ? 'غير مدعوم على Chrome'
                : preferences.dailyReminderEnabled
                ? 'هيرسل ${_dateTimeLabel(daily?.scheduledFor ?? _nextDailyTime(preferences.dailyReminderMinutesSinceMidnight))}'
                : 'متوقف',
          ),
          const Divider(height: AppSpacing.lg, color: AppColors.divider),
          _NotificationRow(
            title: 'تحذير ميزانية اليوم',
            body: 'يظهر عند الاقتراب من ميزانية اليوم.',
            meta: unsupported
                ? 'غير مدعوم على Chrome'
                : preferences.budgetWarningEnabled
                ? 'ذكي حسب الصرف'
                : 'متوقف',
          ),
        ],
      ),
    );
  }
}

class _HistoryPanel extends StatelessWidget {
  const _HistoryPanel({required this.records, required this.onClear});

  final List<NotificationRecord> records;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'السجل',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              TextButton(
                key: const Key('notification-history-clear'),
                onPressed: records.isEmpty ? null : onClear,
                child: const Text('مسح'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (records.isEmpty)
            Text(
              'لسه مفيش تنبيهات قديمة.',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            for (final record in records) ...[
              _NotificationRow(
                title: record.title,
                body: record.body,
                meta:
                    '${record.statusLabel} • ${_dateTimeLabel(record.deliveredAt ?? record.updatedAt)}',
              ),
              if (record != records.last)
                const Divider(height: AppSpacing.lg, color: AppColors.divider),
            ],
        ],
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.title,
    required this.body,
    required this.meta,
  });

  final String title;
  final String body;
  final String meta;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(body, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                meta,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PermissionBanner extends StatelessWidget {
  const _PermissionBanner({
    required this.status,
    required this.onRequestPermission,
  });

  final NotificationPermissionStatus status;
  final VoidCallback onRequestPermission;

  @override
  Widget build(BuildContext context) {
    final tone = switch (status) {
      NotificationPermissionStatus.granted => AppColors.success,
      NotificationPermissionStatus.denied => AppColors.secondary,
      NotificationPermissionStatus.unsupported => AppColors.textSecondary,
      NotificationPermissionStatus.unknown => AppColors.primary,
    };
    final title = switch (status) {
      NotificationPermissionStatus.granted => 'صلاحية التنبيهات مفعلة',
      NotificationPermissionStatus.denied => 'التنبيهات محتاجة صلاحية',
      NotificationPermissionStatus.unsupported => 'غير مدعومة على Chrome',
      NotificationPermissionStatus.unknown => 'بنفحص حالة التنبيهات',
    };

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: tone.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          child: Icon(Icons.notifications_none_rounded, color: tone),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        if (status == NotificationPermissionStatus.denied ||
            status == NotificationPermissionStatus.unknown)
          TextButton(
            key: const Key('notification-permission-button'),
            onPressed: onRequestPermission,
            child: const Text('تفعيل'),
          ),
      ],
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

TimeOfDay _timeFromMinutes(int minutes) {
  return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
}

String _formatTime(int minutes) {
  final time = _timeFromMinutes(minutes);
  final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.period == DayPeriod.am ? 'ص' : 'م';
  return '$hour:$minute $period';
}

DateTime _nextDailyTime(int minutesSinceMidnight) {
  final now = DateTime.now();
  final scheduled = DateTime(
    now.year,
    now.month,
    now.day,
    minutesSinceMidnight ~/ 60,
    minutesSinceMidnight % 60,
  );
  return scheduled.isAfter(now)
      ? scheduled
      : scheduled.add(const Duration(days: 1));
}

String _dateTimeLabel(DateTime date) {
  return '${date.day}/${date.month} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}
