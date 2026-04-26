import '../../dashboard/domain/dashboard_models.dart';
import '../../expenses/domain/expense_record.dart';
import 'insights_models.dart';

class InsightsEngine {
  const InsightsEngine();

  InsightsSnapshot calculate({
    required List<ExpenseRecord> expenses,
    required BudgetSummary budget,
    required DateTime now,
    required int cycleDay,
    required int daysInCycle,
    required DateTime cycleStart,
    required DateTime cycleEnd,
  }) {
    final today = _dateOnly(now);
    final cycleExpenses = expenses.where((expense) {
      final date = _dateOnly(expense.spentAt);
      return !date.isBefore(_dateOnly(cycleStart)) && date.isBefore(_dateOnly(cycleEnd));
    }).toList(growable: false);
    final spentSoFar = cycleExpenses.fold(0.0, (total, item) => total + item.amount);
    final safeCycleDay = cycleDay <= 0 ? 1 : cycleDay;
    final safeDaysInCycle = daysInCycle <= 0 ? safeCycleDay : daysInCycle;
    final averageDailySpend = spentSoFar / safeCycleDay;
    final planLimit = budget.monthlySpendable + budget.openingBalance;
    final effectiveDailyBudget = budget.baseDailyLimit > 0
        ? budget.baseDailyLimit
        : budget.monthlySpendable / safeDaysInCycle;
    final forecast = MonthlyForecast(
      expectedTotalSpend: averageDailySpend * safeDaysInCycle,
      averageDailySpend: averageDailySpend,
      planLimit: planLimit,
      isOnTrack: averageDailySpend * safeDaysInCycle <= planLimit,
    );
    final categorySummaries = _categorySummaries(cycleExpenses, spentSoFar);
    final todaySpent = _sumInRange(cycleExpenses, today, _addDays(today, 1));
    final todayCapacity = todaySpent + budget.dailyAvailable;
    final dailySummary = _buildPeriodSummary(
      period: SummaryPeriod.day,
      expenses: cycleExpenses,
      currentStart: today,
      currentEndExclusive: _addDays(today, 1),
      comparisonStart: _addDays(today, -1),
      comparisonEndExclusive: today,
      effectiveDailyBudget: effectiveDailyBudget,
      savingsOnTrack: forecast.isOnTrack,
    );
    final currentWeekStart = _startOfWeek(today);
    final currentWeekEndExclusive = _addDays(today, 1);
    final weekDaysCount = _daysBetween(currentWeekStart, currentWeekEndExclusive);
    final previousWeekStart = _addDays(currentWeekStart, -7);
    final previousWeekEndExclusive = _addDays(previousWeekStart, weekDaysCount);
    final weeklySummary = _buildPeriodSummary(
      period: SummaryPeriod.week,
      expenses: cycleExpenses,
      currentStart: currentWeekStart,
      currentEndExclusive: currentWeekEndExclusive,
      comparisonStart: previousWeekStart,
      comparisonEndExclusive: previousWeekEndExclusive,
      effectiveDailyBudget: effectiveDailyBudget,
      savingsOnTrack: forecast.isOnTrack,
    );
    final currentMonthStart = DateTime(today.year, today.month, 1);
    final currentMonthEndExclusive = _addDays(today, 1);
    final monthDaysCount = _daysBetween(currentMonthStart, currentMonthEndExclusive);
    final previousMonthStart = DateTime(today.year, today.month - 1, 1);
    final nextOfPreviousMonth = DateTime(today.year, today.month, 1);
    final previousMonthRequestedEnd = _addDays(previousMonthStart, monthDaysCount);
    final previousMonthEndExclusive = previousMonthRequestedEnd.isAfter(nextOfPreviousMonth)
        ? nextOfPreviousMonth
        : previousMonthRequestedEnd;
    final monthlySummary = _buildPeriodSummary(
      period: SummaryPeriod.month,
      expenses: cycleExpenses,
      currentStart: currentMonthStart,
      currentEndExclusive: currentMonthEndExclusive,
      comparisonStart: previousMonthStart,
      comparisonEndExclusive: previousMonthEndExclusive,
      effectiveDailyBudget: effectiveDailyBudget,
      savingsOnTrack: forecast.isOnTrack,
    );
    final insights = <InsightItem>[
      if (cycleExpenses.isEmpty)
        const InsightItem(
          type: InsightType.info,
          title: 'سجل أول مصروف',
          reason: 'التحليل يحتاج مصروف واحد على الأقل عشان يبقى مفيد.',
          action: 'ابدأ بتسجيل مصروف اليوم.',
          importance: 100,
        )
      else ...[
        if (budget.currentDeficit > 0)
          InsightItem(
            type: InsightType.warning,
            title: 'أنت سابق المتاح الحالي',
            reason:
                'متجاوز المتاح الحالي بـ ${_formatAmount(budget.currentDeficit)} جنيه، وده معناه إنك دخلت في عجز فعلي.',
            action: 'وقف الصرف غير الضروري لحد ما ترجع للموجب.',
            importance: 95,
          ),
        if (budget.deficitFromPreviousDays > 0 && budget.currentDeficit == 0)
          InsightItem(
            type: InsightType.warning,
            title: 'لسه بتعوض عجز قديم',
            reason:
                'قبل النهارده كان عندك عجز مرحل ${_formatAmount(budget.deficitFromPreviousDays)} جنيه من الأيام اللي فاتت.',
            action: 'خلي صرف اليوم للضروري فقط لحد ما العجز يختفي.',
            importance: 88,
          ),
        if (todaySpent > budget.baseDailyLimit && budget.savedFromPreviousDays > 0)
          InsightItem(
            type: InsightType.info,
            title: 'صرفت فوق حد اليوم لكن الموفر غطا الفرق',
            reason:
                'حد اليوم ${_formatAmount(budget.baseDailyLimit)} جنيه وصرفت ${_formatAmount(todaySpent)}، والفرق اتغطى من الموفر السابق.',
            action: 'راقب الرصيد المرحل عشان مايتسحبش بسرعة.',
            importance: 70,
          ),
        if (todayCapacity > 0 && todaySpent >= todayCapacity * 0.8)
          InsightItem(
            type: InsightType.warning,
            title: 'خفف الصرف لباقي اليوم',
            reason:
                'صرفت ${_formatAmount(todaySpent)} جنيه من المتاح الحالي تقريبًا.',
            action: 'خلي أي صرف جديد ضروري فقط.',
            importance: 90,
          ),
        if (dailySummary.rating == SummaryRating.excellent)
          const InsightItem(
            type: InsightType.success,
            title: 'يومك ماشي في السليم',
            reason: 'صرفك اليوم أقل من الميزانية المخططة، وفي مساحة آمنة للحركة.',
            action: 'كمّل بنفس الهدوء وسجل المصروفات أول بأول.',
            importance: 65,
          ),
        if (!forecast.isOnTrack)
          InsightItem(
            type: InsightType.warning,
            title: 'الخطة محتاجة تهدئة',
            reason:
                'لو كملت بنفس المعدل، المتوقع ${_formatAmount(forecast.expectedTotalSpend)} جنيه مقابل حد آمن ${_formatAmount(forecast.planLimit)} جنيه لنهاية الدورة.',
            action: 'قلل الصرف اليومي أو راجع هدف التوفير.',
            importance: 80,
          ),
        if (categorySummaries.isNotEmpty &&
            categorySummaries.first.percent >= 0.35)
          InsightItem(
            type: InsightType.info,
            title: '${categorySummaries.first.category} أعلى فئة',
            reason:
                'الفئة دي واخدة ${_formatPercent(categorySummaries.first.percent)} من صرف الدورة.',
            action: 'راجع آخر مصروفاتها وشوف لو فيها حاجة تتأجل.',
            importance: 55,
          ),
        if (forecast.isOnTrack && budget.savedFromPreviousDays > 0)
          InsightItem(
            type: InsightType.success,
            title: 'عندك موفر من الأيام اللي فاتت',
            reason:
                'متراكم معاك ${_formatAmount(budget.savedFromPreviousDays)} جنيه فوق حد اليوم، وده بيدي أمان أكبر لباقي الدورة.',
            action: 'حافظ عليه وما تعتبرهوش صرف إضافي ثابت.',
            importance: 30,
          ),
        if (forecast.isOnTrack)
          const InsightItem(
            type: InsightType.success,
            title: 'الخطة ماشية بهدوء',
            reason: 'معدل صرفك الحالي لا يتجاوز حد الدورة الآمن.',
            action: 'استمر وسجل المصروفات أول بأول.',
            importance: 20,
          ),
      ],
    ]..sort((a, b) => b.importance.compareTo(a.importance));

    return InsightsSnapshot(
      primaryInsight: insights.first,
      categorySummaries: categorySummaries,
      averageDailySpend: averageDailySpend,
      monthlyForecast: forecast,
      allInsights: insights,
      dailySummary: dailySummary,
      weeklySummary: weeklySummary,
      monthlySummary: monthlySummary,
    );
  }

  PeriodSpendSummary _buildPeriodSummary({
    required SummaryPeriod period,
    required List<ExpenseRecord> expenses,
    required DateTime currentStart,
    required DateTime currentEndExclusive,
    required DateTime comparisonStart,
    required DateTime comparisonEndExclusive,
    required double effectiveDailyBudget,
    required bool savingsOnTrack,
  }) {
    final currentExpenses = _filterRange(expenses, currentStart, currentEndExclusive);
    final previousExpenses = _filterRange(
      expenses,
      comparisonStart,
      comparisonEndExclusive,
    );
    final currentSpent = currentExpenses.fold(0.0, (sum, item) => sum + item.amount);
    final previousSpent = previousExpenses.fold(0.0, (sum, item) => sum + item.amount);
    final currentDays = _daysBetween(currentStart, currentEndExclusive);
    final budget = effectiveDailyBudget * currentDays;
    final rating = _ratingFor(currentSpent, budget);
    final topCategory = _topCategoryFor(currentExpenses);
    final comparison = PeriodComparison(
      label: period.comparisonLabel,
      currentSpent: currentSpent,
      previousSpent: previousSpent,
    );

    return PeriodSpendSummary(
      period: period,
      rating: rating,
      spent: currentSpent,
      budget: budget,
      topCategory: topCategory,
      comparison: comparison,
      message: _summaryMessage(period, rating),
      savingsOnTrack: savingsOnTrack,
      bestDayLabel: period == SummaryPeriod.day
          ? null
          : _bestDayLabel(period, currentStart, currentEndExclusive, currentExpenses),
    );
  }

  List<CategorySpendSummary> _categorySummaries(
    List<ExpenseRecord> expenses,
    double totalSpend,
  ) {
    final totals = <String, double>{};
    final counts = <String, int>{};
    for (final expense in expenses) {
      totals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
      counts.update(expense.category, (value) => value + 1, ifAbsent: () => 1);
    }

    final summaries = [
      for (final entry in totals.entries)
        CategorySpendSummary(
          category: entry.key,
          total: entry.value,
          percent: totalSpend <= 0 ? 0 : entry.value / totalSpend,
          count: counts[entry.key] ?? 0,
        ),
    ]..sort((a, b) => b.total.compareTo(a.total));

    return summaries;
  }

  List<ExpenseRecord> _filterRange(
    List<ExpenseRecord> expenses,
    DateTime start,
    DateTime endExclusive,
  ) {
    return expenses.where((expense) {
      final date = _dateOnly(expense.spentAt);
      return !date.isBefore(start) && date.isBefore(endExclusive);
    }).toList(growable: false);
  }

  double _sumInRange(
    List<ExpenseRecord> expenses,
    DateTime start,
    DateTime endExclusive,
  ) {
    return _filterRange(expenses, start, endExclusive).fold(
      0.0,
      (sum, item) => sum + item.amount,
    );
  }

  SummaryRating _ratingFor(double spent, double budget) {
    if (budget <= 0) {
      return spent <= 0 ? SummaryRating.excellent : SummaryRating.offTrack;
    }

    final ratio = spent / budget;
    if (ratio <= 0.85) {
      return SummaryRating.excellent;
    }
    if (ratio <= 1.0) {
      return SummaryRating.good;
    }
    if (ratio <= 1.15) {
      return SummaryRating.needsCalm;
    }
    return SummaryRating.offTrack;
  }

  String _topCategoryFor(List<ExpenseRecord> expenses) {
    if (expenses.isEmpty) {
      return 'مفيش صرف';
    }

    final totals = <String, double>{};
    for (final expense in expenses) {
      totals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }

    final top = totals.entries.reduce((left, right) {
      return left.value >= right.value ? left : right;
    });
    return top.key;
  }

  String _summaryMessage(SummaryPeriod period, SummaryRating rating) {
    return switch ((period, rating)) {
      (SummaryPeriod.day, SummaryRating.excellent) => 'ممتاز، يومك ماشي في السليم ✅',
      (SummaryPeriod.day, SummaryRating.good) => 'ماشي كويس، يومك لسه داخل الخطة.',
      (SummaryPeriod.day, SummaryRating.needsCalm) => 'محتاج تهدي شوية علشان ترجع للمسار.',
      (SummaryPeriod.day, SummaryRating.offTrack) => 'خرجت عن الخطة، وبكرة محتاج تهدي شوية علشان ترجع للمسار.',
      (SummaryPeriod.week, SummaryRating.excellent) => 'أسبوعك كان جيد جدًا، والتزامك واضح لحد دلوقتي ✅',
      (SummaryPeriod.week, SummaryRating.good) => 'أسبوعك ماشي كويس ولسه داخل الخطة.',
      (SummaryPeriod.week, SummaryRating.needsCalm) => 'الأسبوع محتاج تهدية بسيطة علشان تكمله في المسار.',
      (SummaryPeriod.week, SummaryRating.offTrack) => 'الأسبوع خرج عن الخطة وعايز هدوء في الأيام الجاية.',
      (SummaryPeriod.month, SummaryRating.excellent) => 'الشهر ماشي ممتاز لحد دلوقتي ✅',
      (SummaryPeriod.month, SummaryRating.good) => 'الشهر لسه داخل الخطة وماشي كويس.',
      (SummaryPeriod.month, SummaryRating.needsCalm) => 'الشهر محتاج تهدية في الصرف علشان ترجع للخطة.',
      (SummaryPeriod.month, SummaryRating.offTrack) => 'الشهر خرج عن الخطة ويحتاج إعادة ضبط للصرف.',
    };
  }

  String _bestDayLabel(
    SummaryPeriod period,
    DateTime start,
    DateTime endExclusive,
    List<ExpenseRecord> expenses,
  ) {
    var cursor = start;
    var bestDay = start;
    double? bestSpent;
    while (cursor.isBefore(endExclusive)) {
      final nextDay = _addDays(cursor, 1);
      final spent = _sumInRange(expenses, cursor, nextDay);
      if (bestSpent == null || spent < bestSpent) {
        bestSpent = spent;
        bestDay = cursor;
      }
      cursor = nextDay;
    }

    return period == SummaryPeriod.week
        ? _arabicWeekday(bestDay)
        : '${bestDay.day} ${_arabicMonth(bestDay)}';
  }

  int _daysBetween(DateTime start, DateTime endExclusive) {
    final startUtc = DateTime.utc(start.year, start.month, start.day);
    final endUtc = DateTime.utc(
      endExclusive.year,
      endExclusive.month,
      endExclusive.day,
    );
    return endUtc.difference(startUtc).inDays;
  }

  DateTime _startOfWeek(DateTime date) {
    final normalized = _dateOnly(date);
    final offset = normalized.weekday % 7;
    return _addDays(normalized, -offset);
  }

  DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  DateTime _addDays(DateTime value, int days) {
    return DateTime(value.year, value.month, value.day + days);
  }

  String _arabicWeekday(DateTime date) {
    const names = {
      DateTime.saturday: 'السبت',
      DateTime.sunday: 'الأحد',
      DateTime.monday: 'الاثنين',
      DateTime.tuesday: 'الثلاثاء',
      DateTime.wednesday: 'الأربعاء',
      DateTime.thursday: 'الخميس',
      DateTime.friday: 'الجمعة',
    };
    return names[date.weekday] ?? '';
  }

  String _arabicMonth(DateTime date) {
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return months[date.month - 1];
  }
}

String _formatAmount(double amount) {
  final value = amount.round().toString();
  return value.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
}

String _formatPercent(double value) {
  return '${(value * 100).round()}%';
}
