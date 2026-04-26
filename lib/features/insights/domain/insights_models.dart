enum InsightType { success, warning, info }

enum SummaryRating { excellent, good, needsCalm, offTrack }

extension SummaryRatingLabel on SummaryRating {
  String get label {
    return switch (this) {
      SummaryRating.excellent => 'ممتاز',
      SummaryRating.good => 'ماشي كويس',
      SummaryRating.needsCalm => 'محتاج تهدي',
      SummaryRating.offTrack => 'خرجت عن الخطة',
    };
  }
}

enum SummaryPeriod { day, week, month }

extension SummaryPeriodLabel on SummaryPeriod {
  String get label {
    return switch (this) {
      SummaryPeriod.day => 'الملخص اليومي',
      SummaryPeriod.week => 'الملخص الأسبوعي',
      SummaryPeriod.month => 'الملخص الشهري',
    };
  }

  String get comparisonLabel {
    return switch (this) {
      SummaryPeriod.day => 'أمس',
      SummaryPeriod.week => 'الأسبوع السابق',
      SummaryPeriod.month => 'الشهر السابق',
    };
  }
}

class InsightItem {
  const InsightItem({
    required this.type,
    required this.title,
    required this.reason,
    required this.action,
    required this.importance,
  });

  final InsightType type;
  final String title;
  final String reason;
  final String action;
  final int importance;
}

class CategorySpendSummary {
  const CategorySpendSummary({
    required this.category,
    required this.total,
    required this.percent,
    required this.count,
  });

  final String category;
  final double total;
  final double percent;
  final int count;
}

class MonthlyForecast {
  const MonthlyForecast({
    required this.expectedTotalSpend,
    required this.averageDailySpend,
    required this.planLimit,
    required this.isOnTrack,
  });

  final double expectedTotalSpend;
  final double averageDailySpend;
  final double planLimit;
  final bool isOnTrack;
}

class PeriodComparison {
  const PeriodComparison({
    required this.label,
    required this.currentSpent,
    required this.previousSpent,
  });

  final String label;
  final double currentSpent;
  final double previousSpent;

  double get difference {
    return currentSpent - previousSpent;
  }

  bool get isHigher {
    return difference > 0;
  }

  bool get isLower {
    return difference < 0;
  }
}

class PeriodSpendSummary {
  const PeriodSpendSummary({
    required this.period,
    required this.rating,
    required this.spent,
    required this.budget,
    required this.topCategory,
    required this.comparison,
    required this.message,
    required this.savingsOnTrack,
    this.bestDayLabel,
  });

  final SummaryPeriod period;
  final SummaryRating rating;
  final double spent;
  final double budget;
  final String topCategory;
  final PeriodComparison comparison;
  final String message;
  final bool savingsOnTrack;
  final String? bestDayLabel;

  double get planDifference {
    return budget - spent;
  }

  bool get isUnderBudget {
    return planDifference >= 0;
  }

  double get percentOfBudget {
    if (budget <= 0) {
      return 0;
    }

    return spent / budget;
  }
}

class InsightsSnapshot {
  const InsightsSnapshot({
    required this.primaryInsight,
    required this.categorySummaries,
    required this.averageDailySpend,
    required this.monthlyForecast,
    required this.allInsights,
    required this.dailySummary,
    required this.weeklySummary,
    required this.monthlySummary,
  });

  final InsightItem primaryInsight;
  final List<CategorySpendSummary> categorySummaries;
  final double averageDailySpend;
  final MonthlyForecast monthlyForecast;
  final List<InsightItem> allInsights;
  final PeriodSpendSummary dailySummary;
  final PeriodSpendSummary weeklySummary;
  final PeriodSpendSummary monthlySummary;
}
