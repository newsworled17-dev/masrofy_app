import 'package:shared_preferences/shared_preferences.dart';

import '../domain/data_management_repository.dart';

class SharedPreferencesDataManagementRepository
    implements DataManagementRepository {
  SharedPreferencesDataManagementRepository({SharedPreferencesAsync? prefs})
    : _prefs = prefs ?? SharedPreferencesAsync();

  static const _setupKey = 'masrofy_setup_profile_v1';
  static const _expensesKey = 'masrofy_expenses_v1';
  static const _savingsKey = 'masrofy_savings_goal_v1';
  static const _notificationPrefsKey = 'masrofy_notification_preferences_v1';
  static const _notificationRecordsKey = 'masrofy_notification_records_v1';
  static const _categoriesKey = 'masrofy_expense_categories_v1';

  final SharedPreferencesAsync _prefs;

  @override
  Future<void> clearExpenses() {
    return _prefs.remove(_expensesKey);
  }

  @override
  Future<void> clearNotificationHistory() {
    return _prefs.remove(_notificationRecordsKey);
  }

  @override
  Future<void> resetAllData() async {
    await _prefs.remove(_setupKey);
    await _prefs.remove(_expensesKey);
    await _prefs.remove(_savingsKey);
    await _prefs.remove(_notificationPrefsKey);
    await _prefs.remove(_notificationRecordsKey);
    await _prefs.remove(_categoriesKey);
  }
}
