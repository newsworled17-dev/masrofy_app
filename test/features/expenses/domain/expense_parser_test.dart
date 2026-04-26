import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/features/expenses/domain/expense_draft.dart';
import 'package:masrofy_app/features/expenses/domain/expense_parser.dart';

void main() {
  group('ExpenseParser', () {
    final now = DateTime(2026, 4, 24, 9, 30);

    test('parses amount category and today from a coffee sentence', () {
      final result = ExpenseParser.parse(
        'صرفت 50 ج في القهوة النهارده',
        now: now,
      );

      expect(result.isConfident, isTrue);
      expect(result.draft.amount, 50);
      expect(result.draft.category, ExpenseCategories.coffee);
      expect(result.draft.spentAt.day, 24);
      expect(result.draft.description, 'القهوة');
    });

    test('parses yesterday transport expense', () {
      final result = ExpenseParser.parse('دفعت 120 مواصلات امبارح', now: now);

      expect(result.draft.amount, 120);
      expect(result.draft.category, ExpenseCategories.transport);
      expect(result.draft.spentAt.day, 23);
    });

    test('parses grocery expense with amount after category', () {
      final result = ExpenseParser.parse('اشتريت بقالة ب 260 جنيه', now: now);

      expect(result.draft.amount, 260);
      expect(result.draft.category, ExpenseCategories.grocery);
      expect(result.isConfident, isTrue);
    });

    test('parses common spoken amount words', () {
      final result = ExpenseParser.parse('صرفت خمسين جنيه قهوة', now: now);

      expect(result.draft.amount, 50);
      expect(result.draft.category, ExpenseCategories.coffee);
    });

    test('parses arabic digits and entertainment aliases', () {
      final result = ExpenseParser.parse('دفعت ١٨٠ رفاهية النهارده', now: now);

      expect(result.draft.amount, 180);
      expect(result.draft.category, ExpenseCategories.entertainment);
    });

    test('maps house aliases to bills without adding a new category', () {
      final result = ExpenseParser.parse('دفعت 1500 ايجار البيت', now: now);

      expect(result.draft.amount, 1500);
      expect(result.draft.category, ExpenseCategories.bills);
    });
  });
}
