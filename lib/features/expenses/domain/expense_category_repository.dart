import 'expense_category.dart';

abstract interface class ExpenseCategoryRepository {
  Stream<List<ExpenseCategory>> watchCategories();

  Future<List<ExpenseCategory>> loadCategories();

  Future<void> saveCategory(ExpenseCategory category);

  Future<void> disableCategory(String id, {required bool disabled});

  Future<void> renameCategory(String id, String newName);

  Future<void> deleteCustomCategory(String id);
}
