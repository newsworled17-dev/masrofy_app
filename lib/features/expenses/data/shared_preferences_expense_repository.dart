import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/expense_draft.dart';
import '../domain/expense_record.dart';
import '../domain/expense_repository.dart';

class SharedPreferencesExpenseRepository implements ExpenseRepository {
  SharedPreferencesExpenseRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _expensesKey = 'masrofy_expenses_v1';

  final SharedPreferencesAsync _preferences;
  final _changes = StreamController<List<ExpenseRecord>>.broadcast();

  @override
  Future<bool> saveExpense(ExpenseDraft draft) async {
    if (!draft.isReadyToSave) {
      return false;
    }

    final expenses = await _loadAll();
    final nextId = expenses.isEmpty
        ? 1
        : expenses.map((item) => item.id).reduce((a, b) => a > b ? a : b) + 1;
    final record = ExpenseRecord(
      id: nextId,
      amount: draft.amount!,
      category: draft.category,
      description: draft.description.trim(),
      spentAt: draft.spentAt,
      source: draft.source,
      transcript: draft.transcript.trim(),
      createdAt: DateTime.now(),
    );
    final updated = [record, ...expenses];

    await _saveAll(updated);
    _changes.add(_sortRecent(updated));
    return true;
  }

  @override
  Stream<List<ExpenseRecord>> watchExpensesForDateRange(
    DateTime start,
    DateTime end,
  ) async* {
    yield _filterRange(await _loadAll(), start, end);
    await for (final expenses in _changes.stream) {
      yield _filterRange(expenses, start, end);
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
    yield _sortRecent(await _loadAll()).take(limit).toList(growable: false);
    await for (final expenses in _changes.stream) {
      yield _sortRecent(expenses).take(limit).toList(growable: false);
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
    final expenses = await _loadAll();
    final updated = [
      for (final expense in expenses)
        expense.category == oldName
            ? ExpenseRecord(
                id: expense.id,
                amount: expense.amount,
                category: newName,
                description: expense.description,
                spentAt: expense.spentAt,
                source: expense.source,
                transcript: expense.transcript,
                createdAt: expense.createdAt,
              )
            : expense,
    ];
    await _saveAll(updated);
    _changes.add(_sortRecent(updated));
  }

  @override
  Future<void> clearExpenses() async {
    await _saveAll(const []);
    _changes.add(const []);
  }

  Future<List<ExpenseRecord>> _loadAll() async {
    final raw = await _preferences.getString(_expensesKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    final items = jsonDecode(raw) as List<Object?>;
    return [
      for (final item in items)
        if (item is Map<String, Object?>) _recordFromJson(item),
    ];
  }

  Future<void> _saveAll(List<ExpenseRecord> expenses) {
    return _preferences.setString(
      _expensesKey,
      jsonEncode([for (final expense in expenses) _recordToJson(expense)]),
    );
  }
}

List<ExpenseRecord> _filterRange(
  List<ExpenseRecord> expenses,
  DateTime start,
  DateTime end,
) {
  return _sortRecent(
    expenses
        .where(
          (item) => !item.spentAt.isBefore(start) && item.spentAt.isBefore(end),
        )
        .toList(growable: false),
  );
}

List<ExpenseRecord> _sortRecent(List<ExpenseRecord> expenses) {
  return [...expenses]..sort((a, b) => b.spentAt.compareTo(a.spentAt));
}

Map<String, Object?> _recordToJson(ExpenseRecord record) {
  return {
    'id': record.id,
    'amount': record.amount,
    'category': record.category,
    'description': record.description,
    'spentAt': record.spentAt.toIso8601String(),
    'source': record.source.name,
    'transcript': record.transcript,
    'createdAt': record.createdAt.toIso8601String(),
  };
}

ExpenseRecord _recordFromJson(Map<String, Object?> json) {
  return ExpenseRecord(
    id: _integer(json['id']),
    amount: _number(json['amount']),
    category: json['category'] as String? ?? ExpenseCategories.other,
    description: json['description'] as String? ?? '',
    spentAt: _date(json['spentAt']),
    source: _source(json['source']),
    transcript: json['transcript'] as String? ?? '',
    createdAt: _date(json['createdAt']),
  );
}

double _number(Object? value) {
  return switch (value) {
    num number => number.toDouble(),
    String text => double.tryParse(text) ?? 0,
    _ => 0,
  };
}

int _integer(Object? value) {
  return switch (value) {
    int number => number,
    num number => number.toInt(),
    String text => int.tryParse(text) ?? 0,
    _ => 0,
  };
}

DateTime _date(Object? value) {
  return switch (value) {
    String text => DateTime.tryParse(text) ?? DateTime.now(),
    _ => DateTime.now(),
  };
}

ExpenseEntrySource _source(Object? value) {
  return ExpenseEntrySource.values.firstWhere(
    (source) => source.name == value,
    orElse: () => ExpenseEntrySource.manual,
  );
}
