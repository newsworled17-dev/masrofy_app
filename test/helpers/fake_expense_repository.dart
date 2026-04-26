import 'dart:async';

import 'package:masrofy_app/features/expenses/domain/expense_draft.dart';
import 'package:masrofy_app/features/expenses/domain/expense_record.dart';
import 'package:masrofy_app/features/expenses/domain/expense_repository.dart';

class FakeExpenseRepository implements ExpenseRepository {
  FakeExpenseRepository([List<ExpenseRecord> initial = const []])
    : _expenses = [...initial];

  final List<ExpenseRecord> _expenses;
  final _changes = StreamController<List<ExpenseRecord>>.broadcast();

  @override
  Future<bool> saveExpense(ExpenseDraft draft) async {
    if (!draft.isReadyToSave) {
      return false;
    }

    final nextId = _expenses.isEmpty
        ? 1
        : _expenses.map((item) => item.id).reduce((a, b) => a > b ? a : b) + 1;
    _expenses.insert(
      0,
      ExpenseRecord(
        id: nextId,
        amount: draft.amount!,
        category: draft.category,
        description: draft.description.trim(),
        spentAt: draft.spentAt,
        source: draft.source,
        transcript: draft.transcript.trim(),
        createdAt: DateTime.now(),
      ),
    );
    _emit();
    return true;
  }

  @override
  Stream<List<ExpenseRecord>> watchExpensesForDateRange(
    DateTime start,
    DateTime end,
  ) async* {
    yield _forRange(start, end);
    await for (final _ in _changes.stream) {
      yield _forRange(start, end);
    }
  }

  @override
  Stream<List<ExpenseRecord>> watchExpensesForCycle(
    DateTime start,
    DateTime end,
  ) async* {
    yield* watchExpensesForDateRange(start, end);
  }

  @override
  Stream<List<ExpenseRecord>> watchRecentExpenses({int limit = 5}) async* {
    yield _recent(limit);
    await for (final _ in _changes.stream) {
      yield _recent(limit);
    }
  }

  @override
  Stream<double> watchSpentTotalForCycle(DateTime start, DateTime end) {
    return watchExpensesForCycle(
      start,
      end,
    ).map((expenses) => expenses.fold(0, (total, item) => total + item.amount));
  }

  @override
  Future<void> renameCategory(String oldName, String newName) async {
    for (var index = 0; index < _expenses.length; index++) {
      final expense = _expenses[index];
      if (expense.category == oldName) {
        _expenses[index] = ExpenseRecord(
          id: expense.id,
          amount: expense.amount,
          category: newName,
          description: expense.description,
          spentAt: expense.spentAt,
          source: expense.source,
          transcript: expense.transcript,
          createdAt: expense.createdAt,
        );
      }
    }
    _emit();
  }

  @override
  Future<void> clearExpenses() async {
    _expenses.clear();
    _emit();
  }

  List<ExpenseRecord> _forRange(DateTime start, DateTime end) {
    return _sorted()
        .where(
          (item) => !item.spentAt.isBefore(start) && item.spentAt.isBefore(end),
        )
        .toList(growable: false);
  }

  List<ExpenseRecord> _recent(int limit) {
    return _sorted().take(limit).toList(growable: false);
  }

  List<ExpenseRecord> _sorted() {
    return [..._expenses]..sort((a, b) => b.spentAt.compareTo(a.spentAt));
  }

  void _emit() {
    _changes.add(_sorted());
  }
}
