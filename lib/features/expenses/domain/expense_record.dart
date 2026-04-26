import 'expense_draft.dart';

class ExpenseRecord {
  const ExpenseRecord({
    required this.id,
    required this.amount,
    required this.category,
    required this.description,
    required this.spentAt,
    required this.source,
    required this.transcript,
    required this.createdAt,
  });

  final int id;
  final double amount;
  final String category;
  final String description;
  final DateTime spentAt;
  final ExpenseEntrySource source;
  final String transcript;
  final DateTime createdAt;

  String get sourceLabel {
    return switch (source) {
      ExpenseEntrySource.voice => 'من الصوت',
      ExpenseEntrySource.manual => 'إدخال يدوي',
    };
  }
}
