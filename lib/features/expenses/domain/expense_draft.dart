enum ExpenseEntrySource { voice, manual }

abstract final class ExpenseCategories {
  static const coffee = 'قهوة';
  static const transport = 'مواصلات';
  static const food = 'أكل';
  static const grocery = 'بقالة';
  static const bills = 'فواتير';
  static const health = 'صحة';
  static const entertainment = 'ترفيه';
  static const other = 'أخرى';

  static const all = [
    coffee,
    transport,
    food,
    grocery,
    bills,
    health,
    entertainment,
    other,
  ];
}

class ExpenseDraft {
  const ExpenseDraft({
    required this.spentAt,
    this.amount,
    this.category = ExpenseCategories.other,
    this.description = '',
    this.source = ExpenseEntrySource.manual,
    this.transcript = '',
  });

  factory ExpenseDraft.empty({
    DateTime? spentAt,
    ExpenseEntrySource source = ExpenseEntrySource.manual,
  }) {
    return ExpenseDraft(spentAt: spentAt ?? DateTime.now(), source: source);
  }

  final double? amount;
  final String category;
  final String description;
  final DateTime spentAt;
  final ExpenseEntrySource source;
  final String transcript;

  bool get hasValidAmount => amount != null && amount! > 0;

  bool get isReadyToSave => hasValidAmount;

  List<String> get missingFields {
    final fields = <String>[];
    if (!hasValidAmount) {
      fields.add('المبلغ');
    }
    return fields;
  }

  String get sourceLabel {
    return switch (source) {
      ExpenseEntrySource.voice => 'من الصوت',
      ExpenseEntrySource.manual => 'إدخال يدوي',
    };
  }

  ExpenseDraft copyWith({
    double? amount,
    bool clearAmount = false,
    String? category,
    String? description,
    DateTime? spentAt,
    ExpenseEntrySource? source,
    String? transcript,
  }) {
    return ExpenseDraft(
      amount: clearAmount ? null : amount ?? this.amount,
      category: category ?? this.category,
      description: description ?? this.description,
      spentAt: spentAt ?? this.spentAt,
      source: source ?? this.source,
      transcript: transcript ?? this.transcript,
    );
  }
}
