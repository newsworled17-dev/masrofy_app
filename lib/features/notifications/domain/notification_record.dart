enum MasrofyNotificationType { dailyReminder, budgetWarning }

enum MasrofyNotificationStatus { scheduled, opened, ignored }

class NotificationRecord {
  const NotificationRecord({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.payload,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.scheduledFor,
    this.deliveredAt,
    this.openedAt,
  });

  final String id;
  final MasrofyNotificationType type;
  final String title;
  final String body;
  final String payload;
  final DateTime? scheduledFor;
  final DateTime? deliveredAt;
  final DateTime? openedAt;
  final MasrofyNotificationStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isScheduled => status == MasrofyNotificationStatus.scheduled;

  String get typeLabel {
    return switch (type) {
      MasrofyNotificationType.dailyReminder => 'تذكير يومي',
      MasrofyNotificationType.budgetWarning => 'تحذير الميزانية',
    };
  }

  String get statusLabel {
    return switch (status) {
      MasrofyNotificationStatus.scheduled => 'مجدول',
      MasrofyNotificationStatus.opened => 'تم فتحه',
      MasrofyNotificationStatus.ignored => 'لم يتم فتحه',
    };
  }
}
