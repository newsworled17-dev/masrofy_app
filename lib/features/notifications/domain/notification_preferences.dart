class NotificationPreferences {
  const NotificationPreferences({
    required this.dailyReminderEnabled,
    required this.dailyReminderMinutesSinceMidnight,
    required this.budgetWarningEnabled,
    required this.lastBudgetWarningShownAt,
    required this.updatedAt,
  });

  factory NotificationPreferences.defaults({DateTime? now}) {
    return NotificationPreferences(
      dailyReminderEnabled: false,
      dailyReminderMinutesSinceMidnight: 20 * 60,
      budgetWarningEnabled: true,
      lastBudgetWarningShownAt: null,
      updatedAt: now ?? DateTime.now(),
    );
  }

  final bool dailyReminderEnabled;
  final int dailyReminderMinutesSinceMidnight;
  final bool budgetWarningEnabled;
  final DateTime? lastBudgetWarningShownAt;
  final DateTime updatedAt;

  NotificationPreferences copyWith({
    bool? dailyReminderEnabled,
    int? dailyReminderMinutesSinceMidnight,
    bool? budgetWarningEnabled,
    DateTime? lastBudgetWarningShownAt,
    bool clearLastBudgetWarningShownAt = false,
    DateTime? updatedAt,
  }) {
    return NotificationPreferences(
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      dailyReminderMinutesSinceMidnight:
          dailyReminderMinutesSinceMidnight ??
          this.dailyReminderMinutesSinceMidnight,
      budgetWarningEnabled: budgetWarningEnabled ?? this.budgetWarningEnabled,
      lastBudgetWarningShownAt: clearLastBudgetWarningShownAt
          ? null
          : lastBudgetWarningShownAt ?? this.lastBudgetWarningShownAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum NotificationPermissionStatus { unknown, granted, denied, unsupported }
