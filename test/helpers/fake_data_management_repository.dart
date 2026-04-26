import 'package:masrofy_app/features/settings/domain/data_management_repository.dart';

class FakeDataManagementRepository implements DataManagementRepository {
  bool expensesCleared = false;
  bool notificationHistoryCleared = false;
  bool allReset = false;

  @override
  Future<void> clearExpenses() async {
    expensesCleared = true;
  }

  @override
  Future<void> clearNotificationHistory() async {
    notificationHistoryCleared = true;
  }

  @override
  Future<void> resetAllData() async {
    allReset = true;
  }
}
