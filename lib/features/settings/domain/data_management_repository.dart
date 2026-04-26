abstract interface class DataManagementRepository {
  Future<void> clearExpenses();

  Future<void> clearNotificationHistory();

  Future<void> resetAllData();
}
