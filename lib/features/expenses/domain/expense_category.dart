import 'expense_draft.dart';

class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    required this.name,
    required this.isDefault,
    required this.isEnabled,
  });

  final String id;
  final String name;
  final bool isDefault;
  final bool isEnabled;

  ExpenseCategory copyWith({String? name, bool? isEnabled}) {
    return ExpenseCategory(
      id: id,
      name: name ?? this.name,
      isDefault: isDefault,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }
}

abstract final class DefaultExpenseCategories {
  static const all = [
    ExpenseCategory(
      id: 'coffee',
      name: ExpenseCategories.coffee,
      isDefault: true,
      isEnabled: true,
    ),
    ExpenseCategory(
      id: 'transport',
      name: ExpenseCategories.transport,
      isDefault: true,
      isEnabled: true,
    ),
    ExpenseCategory(
      id: 'food',
      name: ExpenseCategories.food,
      isDefault: true,
      isEnabled: true,
    ),
    ExpenseCategory(
      id: 'grocery',
      name: ExpenseCategories.grocery,
      isDefault: true,
      isEnabled: true,
    ),
    ExpenseCategory(
      id: 'bills',
      name: ExpenseCategories.bills,
      isDefault: true,
      isEnabled: true,
    ),
    ExpenseCategory(
      id: 'health',
      name: ExpenseCategories.health,
      isDefault: true,
      isEnabled: true,
    ),
    ExpenseCategory(
      id: 'entertainment',
      name: ExpenseCategories.entertainment,
      isDefault: true,
      isEnabled: true,
    ),
    ExpenseCategory(
      id: 'other',
      name: ExpenseCategories.other,
      isDefault: true,
      isEnabled: true,
    ),
  ];
}
