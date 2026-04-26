import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../domain/notification_preferences.dart';
import 'notification_scheduler_service.dart';

class FlutterLocalNotificationSchedulerService
    implements NotificationSchedulerService {
  FlutterLocalNotificationSchedulerService({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _dailyReminderId = 7001;
  static const _budgetWarningId = 7002;
  static const _channelId = 'masrofy_local_notifications';
  static const _channelName = 'تنبيهات مصروفي';

  final FlutterLocalNotificationsPlugin _plugin;
  final _openedPayloads = StreamController<String>.broadcast();
  bool _initialized = false;

  @override
  Stream<String> get openedPayloads => _openedPayloads.stream;

  @override
  Future<void> initialize() async {
    if (_initialized || kIsWeb) {
      return;
    }

    await _configureTimezone();
    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.trim().isNotEmpty) {
          _openedPayloads.add(payload);
        }
      },
    );
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    final launchPayload =
        launchDetails?.notificationResponse?.payload?.trim() ?? '';
    if (launchPayload.isNotEmpty) {
      _openedPayloads.add(launchPayload);
    }
    _initialized = true;
  }

  @override
  Future<NotificationPermissionStatus> permissionStatus() async {
    if (kIsWeb) {
      return NotificationPermissionStatus.unsupported;
    }

    await initialize();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final enabled = await android?.areNotificationsEnabled();
      return enabled == true
          ? NotificationPermissionStatus.granted
          : NotificationPermissionStatus.denied;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final settings = await ios?.checkPermissions();
      return settings?.isEnabled == true
          ? NotificationPermissionStatus.granted
          : NotificationPermissionStatus.denied;
    }

    return NotificationPermissionStatus.unsupported;
  }

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    if (kIsWeb) {
      return NotificationPermissionStatus.unsupported;
    }

    await initialize();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final granted = await android?.requestNotificationsPermission();
      return granted == true
          ? NotificationPermissionStatus.granted
          : NotificationPermissionStatus.denied;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final granted = await ios?.requestPermissions(
        alert: true,
        sound: true,
        badge: true,
      );
      return granted == true
          ? NotificationPermissionStatus.granted
          : NotificationPermissionStatus.denied;
    }

    return NotificationPermissionStatus.unsupported;
  }

  @override
  Future<void> scheduleDailyReminder(
    NotificationPreferences preferences,
  ) async {
    if (!preferences.dailyReminderEnabled || kIsWeb) {
      await cancelDailyReminder();
      return;
    }

    await initialize();
    await _plugin.zonedSchedule(
      id: _dailyReminderId,
      title: 'سجل مصروف اليوم',
      body: 'دقيقة واحدة تكفي عشان الخطة تفضل محسوبة صح.',
      scheduledDate: _nextDailyTime(
        preferences.dailyReminderMinutesSinceMidnight,
      ),
      notificationDetails: _notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'daily_reminder',
    );
  }

  @override
  Future<void> cancelDailyReminder() {
    return _plugin.cancel(id: _dailyReminderId);
  }

  @override
  Future<void> showBudgetWarning({
    required String title,
    required String body,
  }) async {
    if (kIsWeb) {
      return;
    }

    await initialize();
    await _plugin.show(
      id: _budgetWarningId,
      title: title,
      body: body,
      notificationDetails: _notificationDetails(
        importance: Importance.high,
        priority: Priority.high,
      ),
      payload: 'budget_warning',
    );
  }

  @override
  Future<void> cancelAllMasrofyNotifications() async {
    await _plugin.cancel(id: _dailyReminderId);
    await _plugin.cancel(id: _budgetWarningId);
  }

  Future<void> _configureTimezone() async {
    tz.initializeTimeZones();
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
  }

  tz.TZDateTime _nextDailyTime(int minutesSinceMidnight) {
    final now = tz.TZDateTime.now(tz.local);
    final hour = minutesSinceMidnight ~/ 60;
    final minute = minutesSinceMidnight % 60;
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    return scheduled;
  }

  NotificationDetails _notificationDetails({
    Importance importance = Importance.defaultImportance,
    Priority priority = Priority.defaultPriority,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'تذكيرات محلية لمتابعة المصروف والخطة.',
        importance: importance,
        priority: priority,
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }
}
