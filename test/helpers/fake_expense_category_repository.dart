import 'dart:async';

import 'package:masrofy_app/features/expenses/domain/expense_category.dart';
import 'package:masrofy_app/features/expenses/domain/expense_category_repository.dart';

class FakeExpenseCategoryRepository implements ExpenseCategoryRepository {
  FakeExpenseCategoryRepository([
    List<ExpenseCategory> initial = DefaultExpenseCategories.all,
  ]) : categories = [...initial];

  final List<ExpenseCategory> categories;
  final _changes = StreamController<List<ExpenseCategory>>.broadcast();

  @override
  Stream<List<ExpenseCategory>> watchCategories() async* {
    yield categories;
    yield* _changes.stream;
  }

  @override
  Future<List<ExpenseCategory>> loadCategories() async => categories;

  @override
  Future<void> saveCategory(ExpenseCategory category) async {
    final index = categories.indexWhere((item) => item.id == category.id);
    if (index == -1) {
      categories.add(category);
    } else {
      categories[index] = category;
    }
    _emit();
  }

  @override
  Future<void> disableCategory(String id, {required bool disabled}) async {
    final index = categories.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }
    categories[index] = categories[index].copyWith(isEnabled: !disabled);
    _emit();
  }

  @override
  Future<void> renameCategory(String id, String newName) async {
    final index = categories.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }
    categories[index] = categories[index].copyWith(name: newName);
    _emit();
  }

  @override
  Future<void> deleteCustomCategory(String id) async {
    categories.removeWhere((item) => item.id == id && !item.isDefault);
    _emit();
  }

  void _emit() {
    _changes.add([...categories]);
  }
}
