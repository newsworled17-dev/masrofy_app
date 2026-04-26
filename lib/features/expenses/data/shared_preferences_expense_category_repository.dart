import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/expense_category.dart';
import '../domain/expense_category_repository.dart';
import '../domain/expense_repository.dart';

class SharedPreferencesExpenseCategoryRepository
    implements ExpenseCategoryRepository {
  SharedPreferencesExpenseCategoryRepository(
    this._expenseRepository, {
    SharedPreferencesAsync? preferences,
  }) : _preferences = preferences ?? SharedPreferencesAsync();

  static const _categoriesKey = 'masrofy_expense_categories_v1';

  final ExpenseRepository _expenseRepository;
  final SharedPreferencesAsync _preferences;
  final _changes = StreamController<List<ExpenseCategory>>.broadcast();

  @override
  Stream<List<ExpenseCategory>> watchCategories() async* {
    yield await loadCategories();
    yield* _changes.stream;
  }

  @override
  Future<List<ExpenseCategory>> loadCategories() async {
    final raw = await _preferences.getString(_categoriesKey);
    if (raw == null || raw.isEmpty) {
      await _saveAll(DefaultExpenseCategories.all);
      return DefaultExpenseCategories.all;
    }

    final items = jsonDecode(raw) as List<Object?>;
    return [
      for (final item in items)
        if (item is Map<String, Object?>) _fromJson(item),
    ];
  }

  @override
  Future<void> saveCategory(ExpenseCategory category) async {
    final categories = await loadCategories();
    final index = categories.indexWhere((item) => item.id == category.id);
    final updated = [...categories];
    if (index == -1) {
      updated.add(category);
    } else {
      updated[index] = category;
    }
    await _saveAndEmit(updated);
  }

  @override
  Future<void> disableCategory(String id, {required bool disabled}) async {
    final categories = await loadCategories();
    await _saveAndEmit([
      for (final category in categories)
        category.id == id ? category.copyWith(isEnabled: !disabled) : category,
    ]);
  }

  @override
  Future<void> renameCategory(String id, String newName) async {
    final categories = await loadCategories();
    ExpenseCategory? old;
    for (final category in categories) {
      if (category.id == id) {
        old = category;
        break;
      }
    }
    if (old == null || newName.trim().isEmpty || old.name == newName.trim()) {
      return;
    }

    await _saveAndEmit([
      for (final category in categories)
        category.id == id ? category.copyWith(name: newName.trim()) : category,
    ]);
    await _expenseRepository.renameCategory(old.name, newName.trim());
  }

  @override
  Future<void> deleteCustomCategory(String id) async {
    final categories = await loadCategories();
    await _saveAndEmit([
      for (final category in categories)
        if (category.id != id || category.isDefault) category,
    ]);
  }

  Future<void> _saveAndEmit(List<ExpenseCategory> categories) async {
    await _saveAll(categories);
    _changes.add(categories);
  }

  Future<void> _saveAll(List<ExpenseCategory> categories) {
    return _preferences.setString(
      _categoriesKey,
      jsonEncode([for (final category in categories) _toJson(category)]),
    );
  }
}

Map<String, Object?> _toJson(ExpenseCategory category) {
  return {
    'id': category.id,
    'name': category.name,
    'isDefault': category.isDefault,
    'isEnabled': category.isEnabled,
  };
}

ExpenseCategory _fromJson(Map<String, Object?> json) {
  return ExpenseCategory(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    isDefault: json['isDefault'] as bool? ?? false,
    isEnabled: json['isEnabled'] as bool? ?? true,
  );
}
