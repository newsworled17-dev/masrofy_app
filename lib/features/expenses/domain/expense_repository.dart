import 'expense_draft.dart';
import 'expense_record.dart';

abstract interface class ExpenseRepository {
  Future<bool> saveExpense(ExpenseDraft draft);

  Stream<List<ExpenseRecord>> watchExpensesForDateRange(
    DateTime start,
    DateTime end,
  );

  Stream<List<ExpenseRecord>> watchExpensesForCycle(
    DateTime start,
    DateTime end,
  );

  Stream<List<ExpenseRecord>> watchRecentExpenses({int limit = 5});

  Stream<double> watchSpentTotalForCycle(DateTime start, DateTime end);

  Future<void> renameCategory(String oldName, String newName);

  Future<void> clearExpenses();
}
