import 'package:drift/drift.dart';

import '../../../core/data/local/app_database.dart';
import '../domain/savings_goal.dart';
import '../domain/savings_goal_repository.dart';

class DriftSavingsGoalRepository implements SavingsGoalRepository {
  const DriftSavingsGoalRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<SavingsGoal?> watchGoal() {
    return _database
        .select(_database.savingsGoalRows)
        .watchSingleOrNull()
        .map((row) => row == null ? null : _mapGoal(row));
  }

  @override
  Future<SavingsGoal?> loadGoal() async {
    final row = await _database
        .select(_database.savingsGoalRows)
        .getSingleOrNull();
    return row == null ? null : _mapGoal(row);
  }

  @override
  Future<void> saveGoal(SavingsGoal goal) async {
    final now = DateTime.now();

    await _database
        .into(_database.savingsGoalRows)
        .insertOnConflictUpdate(
          SavingsGoalRowsCompanion(
            id: const Value(1),
            targetAmount: Value(goal.targetAmount),
            currentSavedAmount: Value(goal.currentSavedAmount),
            monthlyPlannedSaving: Value(goal.monthlyPlannedSaving),
            startDate: Value(goal.startDate),
            targetDate: Value(goal.targetDate),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }
}

SavingsGoal _mapGoal(SavingsGoalRow row) {
  return SavingsGoal(
    targetAmount: row.targetAmount,
    currentSavedAmount: row.currentSavedAmount,
    monthlyPlannedSaving: row.monthlyPlannedSaving,
    startDate: row.startDate,
    targetDate: row.targetDate,
  );
}
