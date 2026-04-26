import 'package:drift/drift.dart';

import '../../../core/data/local/app_database.dart';
import '../domain/data_management_repository.dart';

class DriftDataManagementRepository implements DataManagementRepository {
  const DriftDataManagementRepository(this._database);

  final AppDatabase _database;

  @override
  Future<void> clearExpenses() {
    return _database.delete(_database.expenseEntryRows).go();
  }

  @override
  Future<void> clearNotificationHistory() {
    return (_database.delete(
      _database.notificationRecordRows,
    )..where((row) => row.status.equals('scheduled').not())).go();
  }

  @override
  Future<void> resetAllData() {
    return _database.transaction(() async {
      await _database.delete(_database.expenseEntryRows).go();
      await _database.delete(_database.notificationRecordRows).go();
      await _database.delete(_database.notificationPreferenceRows).go();
      await _database.delete(_database.expenseCategoryRows).go();
      await _database.delete(_database.savingsGoalRows).go();
      await _database.delete(_database.fixedCommitmentRows).go();
      await _database.delete(_database.setupProfiles).go();
    });
  }
}
