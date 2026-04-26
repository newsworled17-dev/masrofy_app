import 'package:drift/drift.dart';

import '../../../core/data/local/app_database.dart';
import '../domain/expense_category.dart';
import '../domain/expense_category_repository.dart';
import '../domain/expense_repository.dart';

class DriftExpenseCategoryRepository implements ExpenseCategoryRepository {
  const DriftExpenseCategoryRepository(this._database, this._expenseRepository);

  final AppDatabase _database;
  final ExpenseRepository _expenseRepository;

  @override
  Stream<List<ExpenseCategory>> watchCategories() {
    return (_database.select(_database.expenseCategoryRows)
          ..orderBy([(row) => OrderingTerm.asc(row.createdAt)]))
        .watch()
        .asyncMap((rows) async {
          if (rows.isEmpty) {
            await _seedDefaults();
            return DefaultExpenseCategories.all;
          }

          return rows.map(_fromRow).toList(growable: false);
        });
  }

  @override
  Future<List<ExpenseCategory>> loadCategories() async {
    final rows = await (_database.select(
      _database.expenseCategoryRows,
    )..orderBy([(row) => OrderingTerm.asc(row.createdAt)])).get();
    if (rows.isEmpty) {
      await _seedDefaults();
      return DefaultExpenseCategories.all;
    }

    return rows.map(_fromRow).toList(growable: false);
  }

  @override
  Future<void> saveCategory(ExpenseCategory category) {
    final now = DateTime.now();
    return _database
        .into(_database.expenseCategoryRows)
        .insertOnConflictUpdate(
          ExpenseCategoryRowsCompanion(
            id: Value(category.id),
            name: Value(category.name.trim()),
            isDefault: Value(category.isDefault),
            isEnabled: Value(category.isEnabled),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  @override
  Future<void> disableCategory(String id, {required bool disabled}) {
    return (_database.update(
      _database.expenseCategoryRows,
    )..where((row) => row.id.equals(id))).write(
      ExpenseCategoryRowsCompanion(
        isEnabled: Value(!disabled),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> renameCategory(String id, String newName) async {
    final row = await (_database.select(
      _database.expenseCategoryRows,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (row == null) {
      return;
    }

    final trimmed = newName.trim();
    if (trimmed.isEmpty || trimmed == row.name) {
      return;
    }

    await _database.transaction(() async {
      await (_database.update(
        _database.expenseCategoryRows,
      )..where((row) => row.id.equals(id))).write(
        ExpenseCategoryRowsCompanion(
          name: Value(trimmed),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await _expenseRepository.renameCategory(row.name, trimmed);
    });
  }

  @override
  Future<void> deleteCustomCategory(String id) async {
    final row = await (_database.select(
      _database.expenseCategoryRows,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (row == null || row.isDefault) {
      return;
    }

    await (_database.delete(
      _database.expenseCategoryRows,
    )..where((row) => row.id.equals(id))).go();
  }

  Future<void> _seedDefaults() async {
    final now = DateTime.now();
    await _database.batch((batch) {
      batch.insertAllOnConflictUpdate(_database.expenseCategoryRows, [
        for (final category in DefaultExpenseCategories.all)
          ExpenseCategoryRowsCompanion(
            id: Value(category.id),
            name: Value(category.name),
            isDefault: Value(category.isDefault),
            isEnabled: Value(category.isEnabled),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
      ]);
    });
  }
}

ExpenseCategory _fromRow(ExpenseCategoryRow row) {
  return ExpenseCategory(
    id: row.id,
    name: row.name,
    isDefault: row.isDefault,
    isEnabled: row.isEnabled,
  );
}
