import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../onboarding/domain/setup_repository.dart';
import '../domain/notification_preferences.dart';
import '../domain/notification_repository.dart';

class SharedPreferencesNotificationRepository
    implements NotificationRepository {
  SharedPreferencesNotificationRepository(
    this._setupRepository, {
    SharedPreferencesAsync? preferences,
  }) : _preferences = preferences ?? SharedPreferencesAsync();

  static const _preferencesKey = 'masrofy_notification_preferences_v1';

  final SetupRepository _setupRepository;
  final SharedPreferencesAsync _preferences;
  final _changes = StreamController<NotificationPreferences>.broadcast();

  @override
  Stream<NotificationPreferences> watchPreferences() async* {
    yield await loadPreferences();
    yield* _changes.stream;
  }

  @override
  Future<NotificationPreferences> loadPreferences() async {
    final raw = await _preferences.getString(_preferencesKey);
    if (raw != null && raw.isNotEmpty) {
      return _fromJson(jsonDecode(raw) as Map<String, Object?>);
    }

    final seed = await _seedPreferences();
    await savePreferences(seed);
    return seed;
  }

  @override
  Future<void> savePreferences(NotificationPreferences preferences) async {
    await _preferences.setString(
      _preferencesKey,
      jsonEncode(_toJson(preferences)),
    );
    _changes.add(preferences);
  }

  @override
  Future<void> markWarningShown(DateTime shownAt) async {
    final current = await loadPreferences();
    await savePreferences(
      current.copyWith(lastBudgetWarningShownAt: shownAt, updatedAt: shownAt),
    );
  }

  Future<NotificationPreferences> _seedPreferences() async {
    final setup = await _setupRepository.loadProfile();
    if (setup == null) {
      return NotificationPreferences.defaults();
    }

    return NotificationPreferences(
      dailyReminderEnabled: setup.reminder.enabled,
      dailyReminderMinutesSinceMidnight: setup.reminder.minutesSinceMidnight,
      budgetWarningEnabled: true,
      lastBudgetWarningShownAt: null,
      updatedAt: DateTime.now(),
    );
  }
}

Map<String, Object?> _toJson(NotificationPreferences preferences) {
  return {
    'dailyReminderEnabled': preferences.dailyReminderEnabled,
    'dailyReminderMinutesSinceMidnight':
        preferences.dailyReminderMinutesSinceMidnight,
    'budgetWarningEnabled': preferences.budgetWarningEnabled,
    'lastBudgetWarningShownAt': preferences.lastBudgetWarningShownAt
        ?.toIso8601String(),
    'updatedAt': preferences.updatedAt.toIso8601String(),
  };
}

NotificationPreferences _fromJson(Map<String, Object?> json) {
  return NotificationPreferences(
    dailyReminderEnabled: json['dailyReminderEnabled'] as bool? ?? false,
    dailyReminderMinutesSinceMidnight: _integer(
      json['dailyReminderMinutesSinceMidnight'],
      fallback: 20 * 60,
    ),
    budgetWarningEnabled: json['budgetWarningEnabled'] as bool? ?? true,
    lastBudgetWarningShownAt: _optionalDate(json['lastBudgetWarningShownAt']),
    updatedAt: _date(json['updatedAt']),
  );
}

int _integer(Object? value, {required int fallback}) {
  return switch (value) {
    int number => number,
    num number => number.toInt(),
    String text => int.tryParse(text) ?? fallback,
    _ => fallback,
  };
}

DateTime _date(Object? value) {
  return switch (value) {
    String text => DateTime.tryParse(text) ?? DateTime.now(),
    _ => DateTime.now(),
  };
}

DateTime? _optionalDate(Object? value) {
  return switch (value) {
    String text => DateTime.tryParse(text),
    _ => null,
  };
}
