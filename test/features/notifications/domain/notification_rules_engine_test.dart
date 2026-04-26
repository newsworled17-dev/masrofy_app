import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/features/insights/domain/insights_models.dart';
import 'package:masrofy_app/features/notifications/domain/notification_preferences.dart';
import 'package:masrofy_app/features/notifications/domain/notification_rules_engine.dart';

void main() {
  const engine = NotificationRulesEngine();

  test('returns warning when an important budget insight exists', () {
    final message = engine.budgetWarningFor(
      snapshot: _snapshot(
        const InsightItem(
          type: InsightType.warning,
          title: 'خفف الصرف لباقي اليوم',
          reason: 'صرفت معظم ميزانية اليوم.',
          action: 'خلي أي صرف جديد ضروري فقط.',
          importance: 90,
        ),
      ),
      preferences: NotificationPreferences.defaults(),
      now: DateTime(2026, 4, 25, 12),
    );

    expect(message, isNotNull);
    expect(message!.title, 'خفف الصرف لباقي اليوم');
    expect(message.body, 'خلي أي صرف جديد ضروري فقط.');
  });

  test('does not repeat budget warning on the same day', () {
    final message = engine.budgetWarningFor(
      snapshot: _snapshot(
        const InsightItem(
          type: InsightType.warning,
          title: 'الخطة محتاجة تهدئة',
          reason: 'المتوقع أعلى من الحد الآمن.',
          action: 'راجع الصرف اليوم.',
          importance: 80,
        ),
      ),
      preferences: NotificationPreferences.defaults().copyWith(
        lastBudgetWarningShownAt: DateTime(2026, 4, 25, 9),
      ),
      now: DateTime(2026, 4, 25, 18),
    );

    expect(message, isNull);
  });

  test('does not warn when feature is disabled or data is low risk', () {
    expect(
      engine.budgetWarningFor(
        snapshot: _snapshot(
          const InsightItem(
            type: InsightType.success,
            title: 'الخطة ماشية بهدوء',
            reason: 'كل شيء تحت السيطرة.',
            action: 'استمر.',
            importance: 20,
          ),
        ),
        preferences: NotificationPreferences.defaults(),
        now: DateTime(2026, 4, 25),
      ),
      isNull,
    );

    expect(
      engine.budgetWarningFor(
        snapshot: _snapshot(
          const InsightItem(
            type: InsightType.warning,
            title: 'خفف الصرف',
            reason: 'قريب من الحد.',
            action: 'قلل الصرف.',
            importance: 90,
          ),
        ),
        preferences: NotificationPreferences.defaults().copyWith(
          budgetWarningEnabled: false,
        ),
        now: DateTime(2026, 4, 25),
      ),
      isNull,
    );
  });
}

InsightsSnapshot _snapshot(InsightItem item) {
  return InsightsSnapshot(
    primaryInsight: item,
    categorySummaries: const [],
    averageDailySpend: 0,
    monthlyForecast: const MonthlyForecast(
      expectedTotalSpend: 0,
      averageDailySpend: 0,
      planLimit: 1000,
      isOnTrack: true,
    ),
    allInsights: [item],
    dailySummary: _summary(SummaryPeriod.day),
    weeklySummary: _summary(SummaryPeriod.week),
    monthlySummary: _summary(SummaryPeriod.month),
  );
}

PeriodSpendSummary _summary(SummaryPeriod period) {
  return PeriodSpendSummary(
    period: period,
    rating: SummaryRating.good,
    spent: 100,
    budget: 120,
    topCategory: 'أكل',
    comparison: PeriodComparison(
      label: period.comparisonLabel,
      currentSpent: 100,
      previousSpent: 90,
    ),
    message: 'ماشي كويس',
    savingsOnTrack: true,
  );
}
