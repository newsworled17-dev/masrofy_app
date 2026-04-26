class RecordingStreakSummary {
  const RecordingStreakSummary({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalActiveDays,
    required this.totalExpenses,
    required this.hasLoggedToday,
  });

  final int currentStreak;
  final int longestStreak;
  final int totalActiveDays;
  final int totalExpenses;
  final bool hasLoggedToday;
}

class BestWeekSummary {
  const BestWeekSummary({
    required this.start,
    required this.endInclusive,
    required this.spent,
    required this.budget,
    required this.savedAmount,
    required this.isCompleteWeek,
  });

  final DateTime start;
  final DateTime endInclusive;
  final double spent;
  final double budget;
  final double savedAmount;
  final bool isCompleteWeek;
}

enum AchievementBadgeType {
  firstExpense,
  tenExpenses,
  threeDayRecordingStreak,
  firstSevenDaysRecordingStreak,
  firstHundredSaved,
  weekWithoutBudgetBreak,
}

extension AchievementBadgeTypeCopy on AchievementBadgeType {
  String get title {
    return switch (this) {
      AchievementBadgeType.firstExpense => 'أول مصروف',
      AchievementBadgeType.tenExpenses => 'سجلت 10 مصروفات',
      AchievementBadgeType.threeDayRecordingStreak => 'ملتزم 3 أيام متتالية',
      AchievementBadgeType.firstSevenDaysRecordingStreak => 'أول 7 أيام',
      AchievementBadgeType.firstHundredSaved => 'أول 100 جنيه توفير',
      AchievementBadgeType.weekWithoutBudgetBreak => 'أسبوع بدون كسر الميزانية',
    };
  }

  String get description {
    return switch (this) {
      AchievementBadgeType.firstExpense => 'بدأت أول خطوة وسجلت أول مصروف.',
      AchievementBadgeType.tenExpenses => 'وصلت لعشر مصروفات مسجلة داخل التطبيق.',
      AchievementBadgeType.threeDayRecordingStreak => 'سجلت مصروفات 3 أيام متتالية.',
      AchievementBadgeType.firstSevenDaysRecordingStreak => 'حافظت على التسجيل 7 أيام متتالية.',
      AchievementBadgeType.firstHundredSaved => 'جمعت 100 جنيه توفير مقارنة بالخطة.',
      AchievementBadgeType.weekWithoutBudgetBreak => 'مر أسبوع كامل بدون عجز في نهاية أي يوم.',
    };
  }
}

class AchievementBadge {
  const AchievementBadge({
    required this.type,
    required this.isUnlocked,
    required this.progress,
    required this.target,
  });

  final AchievementBadgeType type;
  final bool isUnlocked;
  final double progress;
  final double target;

  String get title => type.title;

  String get description => type.description;

  double get progressRatio {
    if (target <= 0) {
      return 0;
    }

    return (progress / target).clamp(0.0, 1.0).toDouble();
  }
}

class AchievementMetrics {
  const AchievementMetrics({
    required this.recordingStreak,
    required this.currentComplianceStreak,
    required this.longestComplianceStreak,
    required this.totalCompliantDays,
    required this.totalSavedAmount,
    required this.badges,
    this.bestWeek,
  });

  final RecordingStreakSummary recordingStreak;
  final int currentComplianceStreak;
  final int longestComplianceStreak;
  final int totalCompliantDays;
  final double totalSavedAmount;
  final BestWeekSummary? bestWeek;
  final List<AchievementBadge> badges;
}