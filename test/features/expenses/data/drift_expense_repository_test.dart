import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/core/data/local/app_database.dart';
import 'package:masrofy_app/features/expenses/data/drift_expense_category_repository.dart';
import 'package:masrofy_app/features/expenses/data/drift_expense_repository.dart';
import 'package:masrofy_app/features/expenses/domain/expense_draft.dart';

void main() {
  late AppDatabase database;
  late DriftExpenseRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftExpenseRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('saves valid expense and keeps source and transcript', () async {
    final saved = await repository.saveExpense(
      ExpenseDraft(
        amount: 75,
        category: ExpenseCategories.food,
        description: 'سناك',
        spentAt: DateTime(2026, 4, 24, 11),
        source: ExpenseEntrySource.voice,
        transcript: 'صرفت 75 اكل',
      ),
    );

    final expenses = await repository.watchRecentExpenses().first;

    expect(saved, isTrue);
    expect(expenses, hasLength(1));
    expect(expenses.first.amount, 75);
    expect(expenses.first.source, ExpenseEntrySource.voice);
    expect(expenses.first.transcript, 'صرفت 75 اكل');
  });

  test('rejects zero and negative amounts', () async {
    expect(
      await repository.saveExpense(
        ExpenseDraft(amount: 0, spentAt: DateTime(2026, 4, 24)),
      ),
      isFalse,
    );
    expect(
      await repository.saveExpense(
        ExpenseDraft(amount: -20, spentAt: DateTime(2026, 4, 24)),
      ),
      isFalse,
    );

    expect(await repository.watchRecentExpenses().first, isEmpty);
  });

  test('reads expenses from the selected salary cycle only', () async {
    await repository.saveExpense(
      ExpenseDraft(amount: 100, spentAt: DateTime(2026, 4, 10)),
    );
    await repository.saveExpense(
      ExpenseDraft(amount: 200, spentAt: DateTime(2026, 4, 24)),
    );
    await repository.saveExpense(
      ExpenseDraft(amount: 300, spentAt: DateTime(2026, 5, 1)),
    );

    final expenses = await repository
        .watchExpensesForCycle(DateTime(2026, 4, 20), DateTime(2026, 5, 1))
        .first;
    final total = await repository
        .watchSpentTotalForCycle(DateTime(2026, 4, 20), DateTime(2026, 5, 1))
        .first;

    expect(expenses.map((item) => item.amount), [200]);
    expect(total, 200);
  });

  test('reads expenses from an arbitrary date range across cycle boundaries', () async {
    await repository.saveExpense(
      ExpenseDraft(amount: 100, spentAt: DateTime(2026, 4, 28)),
    );
    await repository.saveExpense(
      ExpenseDraft(amount: 200, spentAt: DateTime(2026, 5, 1)),
    );
    await repository.saveExpense(
      ExpenseDraft(amount: 300, spentAt: DateTime(2026, 5, 3)),
    );

    final expenses = await repository
        .watchExpensesForDateRange(DateTime(2026, 4, 28), DateTime(2026, 5, 3))
        .first;

    expect(expenses.map((item) => item.amount), [200, 100]);
  });

  test('orders recent expenses by newest spent date', () async {
    await repository.saveExpense(
      ExpenseDraft(amount: 100, spentAt: DateTime(2026, 4, 23)),
    );
    await repository.saveExpense(
      ExpenseDraft(amount: 200, spentAt: DateTime(2026, 4, 25)),
    );
    await repository.saveExpense(
      ExpenseDraft(amount: 300, spentAt: DateTime(2026, 4, 24)),
    );

    final expenses = await repository.watchRecentExpenses(limit: 2).first;

    expect(expenses.map((item) => item.amount), [200, 300]);
  });

  test(
    'renaming a category updates old expenses in the same transaction',
    () async {
      final categoryRepository = DriftExpenseCategoryRepository(
        database,
        repository,
      );
      await categoryRepository.loadCategories();
      await repository.saveExpense(
        ExpenseDraft(
          amount: 40,
          category: ExpenseCategories.coffee,
          spentAt: DateTime(2026, 4, 24),
        ),
      );

      await categoryRepository.renameCategory('coffee', 'Cafe');

      final expenses = await repository.watchRecentExpenses().first;
      final categories = await categoryRepository.loadCategories();
      expect(expenses.single.category, 'Cafe');
      expect(
        categories.singleWhere((category) => category.id == 'coffee').name,
        'Cafe',
      );
    },
  );
}
