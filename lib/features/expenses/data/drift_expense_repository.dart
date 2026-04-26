import 'package:drift/drift.dart';

import '../../../core/data/local/app_database.dart';
import '../domain/expense_draft.dart';
import '../domain/expense_record.dart';
import '../domain/expense_repository.dart';

class DriftExpenseRepository implements ExpenseRepository {
  const DriftExpenseRepository(this._database);

  final AppDatabase _database;

  @override
  Future<bool> saveExpense(ExpenseDraft draft) async {
    if (!draft.isReadyToSave) {
      return false;
    }

    await _database
        .into(_database.expenseEntryRows)
        .insert(
          ExpenseEntryRowsCompanion.insert(
            amount: draft.amount!,
            category: draft.category,
            description: Value(draft.description.trim()),
            spentAt: draft.spentAt,
            source: draft.source.name,
            transcript: Value(draft.transcript.trim()),
            createdAt: DateTime.now(),
          ),
        );

    return true;
  }

  @override
  Stream<List<ExpenseRecord>> watchExpensesForDateRange(
    DateTime start,
    DateTime end,
  ) {
    final query = _database.select(_database.expenseEntryRows)
      ..where((row) => row.spentAt.isBiggerOrEqualValue(start))
      ..where((row) => row.spentAt.isSmallerThanValue(end))
      ..orderBy([(row) => OrderingTerm.desc(row.spentAt)]);

    return query.watch().map(
      (rows) => rows.map(_mapRecord).toList(growable: false),
    );
  }

  @override
  Stream<List<ExpenseRecord>> watchExpensesForCycle(
    DateTime start,
    DateTime end,
  ) {
    return watchExpensesForDateRange(start, end);
  }

  @override
  Stream<List<ExpenseRecord>> watchRecentExpenses({int limit = 5}) {
    final query = _database.select(_database.expenseEntryRows)
      ..orderBy([(row) => OrderingTerm.desc(row.spentAt)])
      ..limit(limit);

    return query.watch().map(
      (rows) => rows.map(_mapRecord).toList(growable: false),
    );
  }

  @override
  Stream<double> watchSpentTotalForCycle(DateTime start, DateTime end) {
    return watchExpensesForCycle(
      start,
      end,
    ).map((expenses) => expenses.fold(0, (total, item) => total + item.amount));
  }

  @override
  Future<void> renameCategory(String oldName, String newName) {
    return (_database.update(_database.expenseEntryRows)
          ..where((row) => row.category.equals(oldName)))
        .write(ExpenseEntryRowsCompanion(category: Value(newName)));
  }

  @override
  Future<void> clearExpenses() {
    return _database.delete(_database.expenseEntryRows).go();
  }
}

ExpenseRecord _mapRecord(ExpenseEntryRow row) {
  return ExpenseRecord(
    id: row.id,
    amount: row.amount,
    category: row.category,
    description: row.description,
    spentAt: row.spentAt,
    source: _sourceFromName(row.source),
    transcript: row.transcript,
    createdAt: row.createdAt,
  );
}

ExpenseEntrySource _sourceFromName(String name) {
  return ExpenseEntrySource.values.firstWhere(
    (source) => source.name == name,
    orElse: () => ExpenseEntrySource.manual,
  );
}
