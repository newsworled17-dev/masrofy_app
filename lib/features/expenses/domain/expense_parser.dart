import 'expense_draft.dart';

class ExpenseParseResult {
  const ExpenseParseResult({
    required this.transcript,
    required this.draft,
    required this.hasAmount,
    required this.hasCategory,
    required this.hasDateHint,
  });

  final String transcript;
  final ExpenseDraft draft;
  final bool hasAmount;
  final bool hasCategory;
  final bool hasDateHint;

  bool get isConfident => hasAmount && hasCategory;

  List<String> get missingFields {
    final fields = <String>[];
    if (!hasAmount) {
      fields.add('المبلغ');
    }
    if (!hasCategory) {
      fields.add('التصنيف');
    }
    return fields;
  }
}

abstract final class ExpenseParser {
  static ExpenseParseResult parse(String transcript, {DateTime? now}) {
    final parsedAt = now ?? DateTime.now();
    final normalized = _normalize(transcript);
    final amount = _parseAmount(normalized);
    final category = _parseCategory(normalized);
    final spentAt = _parseSpentAt(normalized, parsedAt);
    final description = _parseDescription(transcript, category);

    final draft = ExpenseDraft(
      amount: amount,
      category: category ?? ExpenseCategories.other,
      description: description,
      spentAt: spentAt,
      source: ExpenseEntrySource.voice,
      transcript: transcript.trim(),
    );

    return ExpenseParseResult(
      transcript: transcript.trim(),
      draft: draft,
      hasAmount: amount != null && amount > 0,
      hasCategory: category != null,
      hasDateHint: _hasDateHint(normalized),
    );
  }

  static double? _parseAmount(String text) {
    final numberMatch = RegExp(r'\d+(?:[.,]\d+)?').firstMatch(text);
    if (numberMatch != null) {
      return double.tryParse(numberMatch.group(0)!.replaceAll(',', '.'));
    }

    final amountWords = _amountWords.entries.toList()
      ..sort((a, b) => b.key.length.compareTo(a.key.length));
    for (final entry in amountWords) {
      if (text.contains(entry.key)) {
        return entry.value;
      }
    }

    return null;
  }

  static String? _parseCategory(String text) {
    for (final entry in _categoryAliases.entries) {
      for (final alias in entry.value) {
        if (text.contains(alias)) {
          return entry.key;
        }
      }
    }

    return null;
  }

  static DateTime _parseSpentAt(String text, DateTime now) {
    if (text.contains('امبارح') ||
        text.contains('أمس') ||
        text.contains('امس')) {
      return DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(const Duration(days: 1));
    }

    return DateTime(now.year, now.month, now.day, now.hour, now.minute);
  }

  static bool _hasDateHint(String text) {
    return text.contains('النهارده') ||
        text.contains('النهاردة') ||
        text.contains('اليوم') ||
        text.contains('امبارح') ||
        text.contains('أمس') ||
        text.contains('امس');
  }

  static String _parseDescription(String transcript, String? category) {
    var description = transcript.trim();
    description = description.replaceAll(
      RegExp(r'[\d٠-٩۰-۹]+(?:[.,٫،]\d+)?\s*(?:جنيه|جنية|ج)?'),
      ' ',
    );

    for (final word in _actionWords) {
      description = _removeToken(description, word);
    }

    description = description
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'^[،,.،\s]+|[،,.،\s]+$'), '')
        .trim();

    if (description.isEmpty) {
      return category ?? '';
    }

    return description;
  }

  static String _removeToken(String input, String token) {
    return input.replaceAll(
      RegExp('(^|\\s)${RegExp.escape(token)}(?=\\s|\$)'),
      ' ',
    );
  }

  static String _normalize(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('٫', '.')
        .replaceAll('،', ',')
        .replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (match) {
          const digits = {
            '٠': '0',
            '١': '1',
            '٢': '2',
            '٣': '3',
            '٤': '4',
            '٥': '5',
            '٦': '6',
            '٧': '7',
            '٨': '8',
            '٩': '9',
            '۰': '0',
            '۱': '1',
            '۲': '2',
            '۳': '3',
            '۴': '4',
            '۵': '5',
            '۶': '6',
            '۷': '7',
            '۸': '8',
            '۹': '9',
          };
          return digits[match.group(0)]!;
        });
  }

  static const _categoryAliases = {
    ExpenseCategories.coffee: ['قهوه', 'قهوة', 'كافيه', 'كافي', 'كوفي'],
    ExpenseCategories.transport: [
      'مواصلات',
      'تاكسي',
      'اوبر',
      'اوبير',
      'كريم',
      'مترو',
      'اتوبيس',
      'بنزين',
    ],
    ExpenseCategories.food: [
      'اكل',
      'مطعم',
      'غدا',
      'غداء',
      'فطار',
      'عشا',
      'عشاء',
      'سندوتش',
    ],
    ExpenseCategories.grocery: [
      'بقاله',
      'بقالة',
      'سوبر ماركت',
      'سوبرماركت',
      'ماركت',
      'تموين',
    ],
    ExpenseCategories.bills: [
      'فاتوره',
      'فاتورة',
      'فواتير',
      'بيت',
      'البيت',
      'منزل',
      'ايجار',
      'اجار',
      'غاز',
      'كهربا',
      'كهرباء',
      'مياه',
      'نت',
      'انترنت',
      'موبايل',
    ],
    ExpenseCategories.health: [
      'صحه',
      'صحة',
      'دكتور',
      'عياده',
      'عيادة',
      'صيدليه',
      'صيدلية',
      'علاج',
      'دواء',
    ],
    ExpenseCategories.entertainment: [
      'ترفيه',
      'رفاهيه',
      'رفاهية',
      'فسحه',
      'فسحة',
      'سينما',
      'خروج',
      'العاب',
      'لعبه',
      'لعبة',
    ],
  };

  static const _amountWords = <String, double>{
    'خمسه جنيه': 5,
    'خمس جنيه': 5,
    'عشره': 10,
    'عشرة': 10,
    'عشرين': 20,
    'تلاتين': 30,
    'ثلاثين': 30,
    'اربعين': 40,
    'أربعين': 40,
    'خمسين': 50,
    'ستين': 60,
    'سبعين': 70,
    'تمانين': 80,
    'ثمانين': 80,
    'تسعين': 90,
    'ميه': 100,
    'مية': 100,
    'مئه': 100,
    'مئة': 100,
    'مائتين': 200,
    'ميتين': 200,
  };

  static const _actionWords = [
    'صرفت',
    'دفعت',
    'اشتريت',
    'جبت',
    'خدت',
    'دفعتهم',
    'ب',
    'في',
    'على',
    'علي',
    'النهارده',
    'النهاردة',
    'اليوم',
    'امبارح',
    'أمس',
    'امس',
    'جنيه',
    'جنية',
    'ج',
  ];
}
