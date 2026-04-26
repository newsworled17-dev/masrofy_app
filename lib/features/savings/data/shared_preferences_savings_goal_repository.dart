import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/savings_goal.dart';
import '../domain/savings_goal_repository.dart';

class SharedPreferencesSavingsGoalRepository implements SavingsGoalRepository {
  SharedPreferencesSavingsGoalRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _goalKey = 'masrofy_savings_goal_v1';

  final SharedPreferencesAsync _preferences;
  final _changes = StreamController<SavingsGoal?>.broadcast();

  @override
  Stream<SavingsGoal?> watchGoal() async* {
    yield await loadGoal();
    yield* _changes.stream;
  }

  @override
  Future<SavingsGoal?> loadGoal() async {
    final raw = await _preferences.getString(_goalKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    return _goalFromJson(jsonDecode(raw) as Map<String, Object?>);
  }

  @override
  Future<void> saveGoal(SavingsGoal goal) async {
    await _preferences.setString(_goalKey, jsonEncode(_goalToJson(goal)));
    _changes.add(goal);
  }
}

Map<String, Object?> _goalToJson(SavingsGoal goal) {
  return {
    'targetAmount': goal.targetAmount,
    'currentSavedAmount': goal.currentSavedAmount,
    'monthlyPlannedSaving': goal.monthlyPlannedSaving,
    'startDate': goal.startDate.toIso8601String(),
    'targetDate': goal.targetDate?.toIso8601String(),
  };
}

SavingsGoal _goalFromJson(Map<String, Object?> json) {
  return SavingsGoal(
    targetAmount: _number(json['targetAmount']),
    currentSavedAmount: _number(json['currentSavedAmount']),
    monthlyPlannedSaving: _number(json['monthlyPlannedSaving']),
    startDate: _date(json['startDate']),
    targetDate: _optionalDate(json['targetDate']),
  );
}

double _number(Object? value) {
  return switch (value) {
    num number => number.toDouble(),
    String text => double.tryParse(text) ?? 0,
    _ => 0,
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
