import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/salary_cycle.dart';
import '../domain/setup_profile.dart';
import '../domain/setup_repository.dart';

class SharedPreferencesSetupRepository implements SetupRepository {
  SharedPreferencesSetupRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _profileKey = 'masrofy_setup_profile_v1';

  final SharedPreferencesAsync _preferences;
  final _changes = StreamController<SetupProfile?>.broadcast();

  @override
  Stream<SetupProfile?> watchProfile() async* {
    yield await loadProfile();
    yield* _changes.stream;
  }

  @override
  Future<SetupProfile?> loadProfile() async {
    final raw = await _preferences.getString(_profileKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    final json = jsonDecode(raw) as Map<String, Object?>;
    return _profileFromJson(json);
  }

  @override
  Future<void> saveProfile(SetupProfile profile) async {
    await _preferences.setString(
      _profileKey,
      jsonEncode(_profileToJson(profile)),
    );
    _changes.add(profile);
  }

  @override
  Future<bool> hasCompletedSetup() async {
    return await loadProfile() != null;
  }
}

Map<String, Object?> _profileToJson(SetupProfile profile) {
  return {
    'monthlyIncome': profile.monthlyIncome,
    'salaryCycleStartDay': profile.salaryCycleStartDay,
    'salaryCycle': {
      'type': profile.salaryCycle.type.name,
      'monthlyStartDay': profile.salaryCycle.monthlyStartDay,
      'anchorDate': profile.salaryCycle.anchorDate.toIso8601String(),
    },
    'commitments': [
      for (final commitment in profile.commitments)
        {'name': commitment.name, 'amount': commitment.amount},
    ],
    'savingsGoalTargetAmount': profile.savingsGoalTargetAmount,
    'monthlyPlannedSaving': profile.monthlyPlannedSaving,
    'reminder': {
      'enabled': profile.reminder.enabled,
      'minutesSinceMidnight': profile.reminder.minutesSinceMidnight,
    },
  };
}

SetupProfile _profileFromJson(Map<String, Object?> json) {
  final commitmentsJson = (json['commitments'] as List<Object?>? ?? const []);
  final reminderJson =
      json['reminder'] as Map<String, Object?>? ?? const <String, Object?>{};
  final cycleJson =
      json['salaryCycle'] as Map<String, Object?>? ?? const <String, Object?>{};
  final salaryCycleStartDay = _integer(
    json['salaryCycleStartDay'],
    fallback: 1,
  );

  return SetupProfile(
    monthlyIncome: _number(json['monthlyIncome']),
    salaryCycleStartDay: salaryCycleStartDay,
    salaryCycle: SalaryCyclePreference(
      type: _cycleType(cycleJson['type']),
      monthlyStartDay: _integer(
        cycleJson['monthlyStartDay'],
        fallback: salaryCycleStartDay,
      ),
      anchorDate: _date(cycleJson['anchorDate']),
    ),
    commitments: [
      for (final item in commitmentsJson)
        if (item is Map<String, Object?>)
          FixedCommitment(
            name: item['name'] as String? ?? '',
            amount: _number(item['amount']),
          ),
    ],
    savingsGoalTargetAmount: _number(json['savingsGoalTargetAmount']),
    monthlyPlannedSaving: _number(json['monthlyPlannedSaving']),
    reminder: ReminderPreference(
      enabled: reminderJson['enabled'] as bool? ?? true,
      minutesSinceMidnight: _integer(
        reminderJson['minutesSinceMidnight'],
        fallback: 20 * 60,
      ),
    ),
  );
}

double _number(Object? value) {
  return switch (value) {
    num number => number.toDouble(),
    String text => double.tryParse(text) ?? 0,
    _ => 0,
  };
}

int _integer(Object? value, {int fallback = 0}) {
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

SalaryCycleType _cycleType(Object? value) {
  return SalaryCycleType.values.firstWhere(
    (type) => type.name == value,
    orElse: () => SalaryCycleType.monthly,
  );
}
