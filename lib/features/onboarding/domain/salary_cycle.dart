enum SalaryCycleType { monthly, biweekly, weekly }

class SalaryCyclePreference {
  const SalaryCyclePreference({
    required this.type,
    required this.monthlyStartDay,
    required this.anchorDate,
  });

  factory SalaryCyclePreference.monthly({int startDay = 1, DateTime? now}) {
    final date = now ?? DateTime.now();
    return SalaryCyclePreference(
      type: SalaryCycleType.monthly,
      monthlyStartDay: startDay.clamp(1, 31),
      anchorDate: DateTime(date.year, date.month, 1),
    );
  }

  factory SalaryCyclePreference.weekly({DateTime? anchorDate}) {
    final date = anchorDate ?? DateTime.now();
    return SalaryCyclePreference(
      type: SalaryCycleType.weekly,
      monthlyStartDay: 1,
      anchorDate: DateTime(date.year, date.month, date.day),
    );
  }

  factory SalaryCyclePreference.biweekly({DateTime? anchorDate}) {
    final date = anchorDate ?? DateTime.now();
    return SalaryCyclePreference(
      type: SalaryCycleType.biweekly,
      monthlyStartDay: 1,
      anchorDate: DateTime(date.year, date.month, date.day),
    );
  }

  final SalaryCycleType type;
  final int monthlyStartDay;
  final DateTime anchorDate;

  int get nominalDays {
    return switch (type) {
      SalaryCycleType.monthly => 30,
      SalaryCycleType.biweekly => 14,
      SalaryCycleType.weekly => 7,
    };
  }

  double cyclePortionOfMonthly(double amount) {
    if (type == SalaryCycleType.monthly) {
      return amount;
    }

    return amount * nominalDays / 30;
  }

  SalaryCyclePreference copyWith({
    SalaryCycleType? type,
    int? monthlyStartDay,
    DateTime? anchorDate,
  }) {
    final nextType = type ?? this.type;
    return SalaryCyclePreference(
      type: nextType,
      monthlyStartDay: nextType == SalaryCycleType.monthly
          ? (monthlyStartDay ?? this.monthlyStartDay).clamp(1, 31)
          : 1,
      anchorDate: DateTime(
        (anchorDate ?? this.anchorDate).year,
        (anchorDate ?? this.anchorDate).month,
        (anchorDate ?? this.anchorDate).day,
      ),
    );
  }
}

class SalaryCycle {
  const SalaryCycle({
    required this.start,
    required this.end,
    required this.daysInCycle,
    required this.cycleDay,
    required this.daysRemaining,
  });

  final DateTime start;
  final DateTime end;
  final int daysInCycle;
  final int cycleDay;
  final int daysRemaining;
}

class SalaryCycleEngine {
  const SalaryCycleEngine();

  SalaryCycle currentCycle({
    required DateTime now,
    required SalaryCyclePreference preference,
  }) {
    return switch (preference.type) {
      SalaryCycleType.monthly => _monthlyCycle(now, preference.monthlyStartDay),
      SalaryCycleType.weekly => _fixedCycle(now, preference.anchorDate, 7),
      SalaryCycleType.biweekly => _fixedCycle(now, preference.anchorDate, 14),
    };
  }

  SalaryCycle _monthlyCycle(DateTime now, int startDay) {
    final today = DateTime(now.year, now.month, now.day);
    final currentStart = _clampedDate(today.year, today.month, startDay);
    final cycleStart = currentStart.isAfter(today)
        ? _clampedDate(today.year, today.month - 1, startDay)
        : currentStart;
    final nextCycleStart = _clampedDate(
      cycleStart.year,
      cycleStart.month + 1,
      startDay,
    );

    return _buildCycle(today, cycleStart, nextCycleStart);
  }

  SalaryCycle _fixedCycle(DateTime now, DateTime anchorDate, int cycleDays) {
    final today = DateTime(now.year, now.month, now.day);
    final anchor = DateTime(anchorDate.year, anchorDate.month, anchorDate.day);
    final diff = _calendarDaysBetween(anchor, today);
    final cyclesSinceAnchor = diff >= 0
        ? diff ~/ cycleDays
        : -(((-diff + cycleDays - 1) ~/ cycleDays));
    final cycleStart = _addCalendarDays(anchor, cyclesSinceAnchor * cycleDays);
    final nextCycleStart = _addCalendarDays(cycleStart, cycleDays);

    return _buildCycle(today, cycleStart, nextCycleStart);
  }

  SalaryCycle _buildCycle(DateTime today, DateTime start, DateTime end) {
    final daysInCycle = _calendarDaysBetween(start, end);
    final cycleDay = _calendarDaysBetween(start, today) + 1;
    final daysRemaining = _calendarDaysBetween(today, end);

    return SalaryCycle(
      start: start,
      end: end,
      daysInCycle: daysInCycle <= 0 ? 1 : daysInCycle,
      cycleDay: cycleDay.clamp(1, daysInCycle <= 0 ? 1 : daysInCycle),
      daysRemaining: daysRemaining <= 0 ? 1 : daysRemaining,
    );
  }

  DateTime _clampedDate(int year, int month, int day) {
    final firstOfMonth = DateTime(year, month);
    final lastDay = DateTime(firstOfMonth.year, firstOfMonth.month + 1, 0).day;
    return DateTime(
      firstOfMonth.year,
      firstOfMonth.month,
      day.clamp(1, lastDay),
    );
  }

  int _calendarDaysBetween(DateTime start, DateTime end) {
    final startUtc = DateTime.utc(start.year, start.month, start.day);
    final endUtc = DateTime.utc(end.year, end.month, end.day);
    return endUtc.difference(startUtc).inDays;
  }

  DateTime _addCalendarDays(DateTime date, int days) {
    return DateTime(date.year, date.month, date.day + days);
  }
}
