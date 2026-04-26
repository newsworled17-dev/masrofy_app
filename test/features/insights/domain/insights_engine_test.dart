import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/features/dashboard/domain/dashboard_models.dart';
import 'package:masrofy_app/features/expenses/domain/expense_draft.dart';
import 'package:masrofy_app/features/expenses/domain/expense_record.dart';
import 'package:masrofy_app/features/insights/domain/insights_engine.dart';
import 'package:masrofy_app/features/insights/domain/insights_models.dart';

void main() {
  group('InsightsEngine', () {
    const engine = InsightsEngine();
    final now = DateTime(2026, 4, 24, 12);
    final cycleStart = DateTime(2026, 4, 1);
    final cycleEnd = DateTime(2026, 5, 1);

    test('returns low-data advice when there are no expenses', () {
      final snapshot = engine.calculate(
        expenses: const [],
        budget: _budget(),
        now: now,
        cycleDay: 10,
        daysInCycle: 30,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
      );

      expect(snapshot.primaryInsight.type, InsightType.info);
      expect(snapshot.primaryInsight.title, 'سجل أول مصروف');
      expect(snapshot.categorySummaries, isEmpty);
      expect(snapshot.dailySummary.comparison.label, 'أمس');
      expect(snapshot.weeklySummary.comparison.label, 'الأسبوع السابق');
      expect(snapshot.monthlySummary.comparison.label, 'الشهر السابق');
    });

    test('warns when today spend passes 80 percent of today budget', () {
      final snapshot = engine.calculate(
        expenses: [_expense(amount: 85, spentAt: now)],
        budget: _budget(dailyAvailable: 20),
        now: now,
        cycleDay: 10,
        daysInCycle: 30,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
      );

      expect(snapshot.primaryInsight.title, 'خفف الصرف لباقي اليوم');
      expect(snapshot.primaryInsight.type, InsightType.warning);
    });

    test('warns when monthly forecast exceeds the safe plan limit', () {
      final snapshot = engine.calculate(
        expenses: [
          _expense(amount: 500, spentAt: DateTime(2026, 4, 20)),
          _expense(amount: 500, spentAt: DateTime(2026, 4, 21)),
        ],
        budget: _budget(monthlySpendable: 1000, dailyAvailable: 200),
        now: now,
        cycleDay: 2,
        daysInCycle: 30,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
      );

      expect(
        snapshot.allInsights.map((item) => item.title),
        contains('الخطة محتاجة تهدئة'),
      );
      expect(snapshot.monthlyForecast.isOnTrack, isFalse);
    });

    test('warns immediately when the current allowance is negative', () {
      final snapshot = engine.calculate(
        expenses: [_expense(amount: 200, spentAt: now)],
        budget: _budget(dailyAvailable: -50, monthlyRemaining: 400),
        now: now,
        cycleDay: 10,
        daysInCycle: 30,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
      );

      expect(snapshot.primaryInsight.title, 'أنت سابق المتاح الحالي');
      expect(snapshot.primaryInsight.type, InsightType.warning);
    });

    test('explains when today overspend is covered by saved balance', () {
      final snapshot = engine.calculate(
        expenses: [_expense(amount: 1500, spentAt: now)],
        budget: _budget(
          dailyAvailable: 500,
          baseDailyLimit: 1000,
          carryoverBalance: 1200,
        ),
        now: now,
        cycleDay: 10,
        daysInCycle: 30,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
      );

      expect(
        snapshot.allInsights.map((item) => item.title),
        contains('صرفت فوق حد اليوم لكن الموفر غطا الفرق'),
      );
    });

    test('detects the top category when it dominates spending', () {
      final snapshot = engine.calculate(
        expenses: [
          _expense(amount: 70, category: ExpenseCategories.food),
          _expense(amount: 30, category: ExpenseCategories.coffee),
        ],
        budget: _budget(monthlySpendable: 10000, dailyAvailable: 500),
        now: now,
        cycleDay: 10,
        daysInCycle: 30,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
      );

      expect(snapshot.categorySummaries.first.category, ExpenseCategories.food);
      expect(snapshot.categorySummaries.first.percent, 0.7);
      expect(
        snapshot.allInsights.map((item) => item.title),
        contains('أكل أعلى فئة'),
      );
    });

    test('orders insights by importance', () {
      final snapshot = engine.calculate(
        expenses: [_expense(amount: 900, spentAt: now)],
        budget: _budget(monthlySpendable: 1000, dailyAvailable: 50),
        now: now,
        cycleDay: 1,
        daysInCycle: 30,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
      );

      expect(snapshot.allInsights.first.importance, 90);
      expect(snapshot.primaryInsight.title, 'خفف الصرف لباقي اليوم');
    });

    test('builds a daily summary with yesterday comparison', () {
      final snapshot = engine.calculate(
        expenses: [
          _expense(amount: 180, spentAt: now),
          _expense(amount: 120, spentAt: now, category: ExpenseCategories.food),
          _expense(amount: 260, spentAt: DateTime(2026, 4, 23, 12), category: ExpenseCategories.coffee),
        ],
        budget: _budget(
          monthlySpendable: 6600,
          dailyAvailable: 40,
          baseDailyLimit: 220,
        ),
        now: now,
        cycleDay: 24,
        daysInCycle: 30,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
      );

      expect(snapshot.dailySummary.spent, 300);
      expect(snapshot.dailySummary.budget, 220);
      expect(snapshot.dailySummary.topCategory, ExpenseCategories.food);
      expect(snapshot.dailySummary.comparison.label, 'أمس');
      expect(snapshot.dailySummary.comparison.previousSpent, 260);
      expect(snapshot.dailySummary.rating, SummaryRating.offTrack);
    });

    test('daily summary marks an under-budget day as excellent', () {
      final snapshot = engine.calculate(
        expenses: [
          _expense(amount: 180, spentAt: now, category: ExpenseCategories.food),
          _expense(amount: 210, spentAt: DateTime(2026, 4, 23, 12), category: ExpenseCategories.coffee),
        ],
        budget: _budget(
          monthlySpendable: 6600,
          dailyAvailable: 40,
          baseDailyLimit: 220,
        ),
        now: now,
        cycleDay: 24,
        daysInCycle: 30,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
      );

      expect(snapshot.dailySummary.spent, 180);
      expect(snapshot.dailySummary.budget, 220);
      expect(snapshot.dailySummary.planDifference, 40);
      expect(snapshot.dailySummary.rating, SummaryRating.excellent);
      expect(snapshot.dailySummary.message, 'ممتاز، يومك ماشي في السليم ✅');
      expect(snapshot.dailySummary.topCategory, ExpenseCategories.food);
    });

    test('daily summary shows when budget is broken', () {
      final snapshot = engine.calculate(
        expenses: [
          _expense(amount: 310, spentAt: now, category: ExpenseCategories.food),
          _expense(amount: 180, spentAt: DateTime(2026, 4, 23, 12), category: ExpenseCategories.coffee),
        ],
        budget: _budget(
          monthlySpendable: 6600,
          dailyAvailable: -90,
          baseDailyLimit: 220,
        ),
        now: now,
        cycleDay: 24,
        daysInCycle: 30,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
      );

      expect(snapshot.dailySummary.rating, SummaryRating.offTrack);
      expect(snapshot.dailySummary.planDifference, -90);
      expect(snapshot.dailySummary.message, 'خرجت عن الخطة، وبكرة محتاج تهدي شوية علشان ترجع للمسار.');
    });

    test('weekly summary compares current slice against previous week', () {
      final currentWeekNow = DateTime(2026, 4, 22, 12);
      final snapshot = engine.calculate(
        expenses: [
          _expense(amount: 220, spentAt: DateTime(2026, 4, 18, 12), category: ExpenseCategories.food),
          _expense(amount: 320, spentAt: DateTime(2026, 4, 19, 12), category: ExpenseCategories.food),
          _expense(amount: 420, spentAt: DateTime(2026, 4, 20, 12), category: ExpenseCategories.transport),
          _expense(amount: 460, spentAt: DateTime(2026, 4, 21, 12), category: ExpenseCategories.food),
          _expense(amount: 180, spentAt: DateTime(2026, 4, 22, 12), category: ExpenseCategories.coffee),
          _expense(amount: 500, spentAt: DateTime(2026, 4, 11, 12), category: ExpenseCategories.food),
          _expense(amount: 500, spentAt: DateTime(2026, 4, 12, 12), category: ExpenseCategories.food),
          _expense(amount: 500, spentAt: DateTime(2026, 4, 13, 12), category: ExpenseCategories.transport),
          _expense(amount: 500, spentAt: DateTime(2026, 4, 14, 12), category: ExpenseCategories.transport),
          _expense(amount: 500, spentAt: DateTime(2026, 4, 15, 12), category: ExpenseCategories.transport),
        ],
        budget: _budget(monthlySpendable: 9000, baseDailyLimit: 320, dailyAvailable: 140),
        now: currentWeekNow,
        cycleDay: 22,
        daysInCycle: 30,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
      );

      expect(snapshot.weeklySummary.comparison.label, 'الأسبوع السابق');
      expect(snapshot.weeklySummary.bestDayLabel, isNotEmpty);
      expect(snapshot.weeklySummary.topCategory, ExpenseCategories.food);
    });

    test('monthly summary compares current slice against previous month', () {
      final monthNow = DateTime(2026, 4, 12, 12);
      final snapshot = engine.calculate(
        expenses: [
          _expense(amount: 100, spentAt: DateTime(2026, 4, 1, 12), category: ExpenseCategories.food),
          _expense(amount: 150, spentAt: DateTime(2026, 4, 5, 12), category: ExpenseCategories.food),
          _expense(amount: 220, spentAt: DateTime(2026, 4, 12, 12), category: ExpenseCategories.transport),
          _expense(amount: 300, spentAt: DateTime(2026, 3, 1, 12), category: ExpenseCategories.food),
          _expense(amount: 400, spentAt: DateTime(2026, 3, 5, 12), category: ExpenseCategories.transport),
          _expense(amount: 500, spentAt: DateTime(2026, 3, 12, 12), category: ExpenseCategories.transport),
        ],
        budget: _budget(monthlySpendable: 9000, baseDailyLimit: 250, dailyAvailable: 80),
        now: monthNow,
        cycleDay: 12,
        daysInCycle: 30,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
      );

      expect(snapshot.monthlySummary.comparison.label, 'الشهر السابق');
      expect(snapshot.monthlySummary.topCategory, isNotEmpty);
    });
  });
}

BudgetSummary _budget({
  double monthlySpendable = 10000,
  double monthlyRemaining = 8000,
  double dailyAvailable = 500,
  double baseDailyLimit = 0,
  double carryoverBalance = 0,
  double openingBalance = 0,
}) {
  return BudgetSummary(
    monthlySpendable: monthlySpendable,
    monthlyRemaining: monthlyRemaining,
    dailyAvailable: dailyAvailable,
    spendProgress: 0.2,
    cycleProgress: 0.4,
    statusLabel: 'ضمن الخطة',
    baseDailyLimit: baseDailyLimit,
    carryoverBalance: carryoverBalance,
    openingBalance: openingBalance,
  );
}

ExpenseRecord _expense({
  required double amount,
  DateTime? spentAt,
  String category = ExpenseCategories.food,
}) {
  return ExpenseRecord(
    id: amount.round(),
    amount: amount,
    category: category,
    description: '',
    spentAt: spentAt ?? DateTime(2026, 4, 20),
    source: ExpenseEntrySource.manual,
    transcript: '',
    createdAt: spentAt ?? DateTime(2026, 4, 20),
  );
}
