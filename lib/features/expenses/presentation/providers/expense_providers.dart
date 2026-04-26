import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/local/local_database_providers.dart';
import '../../data/drift_expense_category_repository.dart';
import '../../data/drift_expense_repository.dart';
import '../../data/shared_preferences_expense_category_repository.dart';
import '../../data/shared_preferences_expense_repository.dart';
import '../../domain/expense_category.dart';
import '../../domain/expense_category_repository.dart';
import '../../domain/expense_draft.dart';
import '../../domain/expense_record.dart';
import '../../domain/expense_repository.dart';

typedef ExpenseCycleRange = ({DateTime start, DateTime end});
typedef ExpenseDateRange = ({DateTime start, DateTime end});

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  if (kIsWeb) {
    return SharedPreferencesExpenseRepository();
  }

  return DriftExpenseRepository(ref.watch(appDatabaseProvider));
});

final expensesForDateRangeProvider =
    StreamProvider.family<List<ExpenseRecord>, ExpenseDateRange>((ref, range) {
      return ref
          .watch(expenseRepositoryProvider)
          .watchExpensesForDateRange(range.start, range.end);
    });

final expensesForCycleProvider =
    StreamProvider.family<List<ExpenseRecord>, ExpenseCycleRange>((ref, range) {
      return ref
          .watch(expenseRepositoryProvider)
          .watchExpensesForCycle(range.start, range.end);
    });

final recentExpensesProvider = StreamProvider.family<List<ExpenseRecord>, int>((
  ref,
  limit,
) {
  return ref.watch(expenseRepositoryProvider).watchRecentExpenses(limit: limit);
});

final expenseCategoryRepositoryProvider = Provider<ExpenseCategoryRepository>((
  ref,
) {
  final expenseRepository = ref.watch(expenseRepositoryProvider);
  if (kIsWeb) {
    return SharedPreferencesExpenseCategoryRepository(expenseRepository);
  }

  return DriftExpenseCategoryRepository(
    ref.watch(appDatabaseProvider),
    expenseRepository,
  );
});

final expenseCategoriesProvider = StreamProvider<List<ExpenseCategory>>((ref) {
  return ref.watch(expenseCategoryRepositoryProvider).watchCategories();
});

final enabledExpenseCategoryNamesProvider = Provider<List<String>>((ref) {
  final categories = ref
      .watch(expenseCategoriesProvider)
      .whenOrNull(data: (items) => items);
  final enabled =
      categories
          ?.where((category) => category.isEnabled)
          .map((category) => category.name)
          .where((name) => name.trim().isNotEmpty)
          .toList(growable: false) ??
      ExpenseCategories.all;

  return enabled.isEmpty ? ExpenseCategories.all : enabled;
});
