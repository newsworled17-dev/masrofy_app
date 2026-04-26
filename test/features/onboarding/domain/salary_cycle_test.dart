import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/features/onboarding/domain/salary_cycle.dart';

void main() {
  const engine = SalaryCycleEngine();

  test('monthly cycle clamps salary day to the last day of short months', () {
    final beforePayday = engine.currentCycle(
      now: DateTime(2026, 2, 27),
      preference: SalaryCyclePreference.monthly(
        startDay: 31,
        now: DateTime(2026, 2, 1),
      ),
    );
    final payday = engine.currentCycle(
      now: DateTime(2026, 2, 28),
      preference: SalaryCyclePreference.monthly(
        startDay: 31,
        now: DateTime(2026, 2, 1),
      ),
    );

    expect(beforePayday.start, DateTime(2026, 1, 31));
    expect(beforePayday.end, DateTime(2026, 2, 28));
    expect(payday.start, DateTime(2026, 2, 28));
    expect(payday.cycleDay, 1);
  });

  test('weekly cycle repeats from the anchor date every 7 days', () {
    final cycle = engine.currentCycle(
      now: DateTime(2026, 4, 26),
      preference: SalaryCyclePreference.weekly(anchorDate: DateTime(2026, 4)),
    );

    expect(cycle.start, DateTime(2026, 4, 22));
    expect(cycle.end, DateTime(2026, 4, 29));
    expect(cycle.daysInCycle, 7);
    expect(cycle.cycleDay, 5);
    expect(cycle.daysRemaining, 3);
  });

  test('biweekly cycle repeats from the anchor date every 14 days', () {
    final cycle = engine.currentCycle(
      now: DateTime(2026, 4, 26),
      preference: SalaryCyclePreference.biweekly(anchorDate: DateTime(2026, 4)),
    );

    expect(cycle.start, DateTime(2026, 4, 15));
    expect(cycle.end, DateTime(2026, 4, 29));
    expect(cycle.daysInCycle, 14);
    expect(cycle.cycleDay, 12);
    expect(cycle.daysRemaining, 3);
  });

  test('converts monthly savings and commitments to cycle portions', () {
    expect(SalaryCyclePreference.weekly().cyclePortionOfMonthly(3000), 700);
    expect(SalaryCyclePreference.biweekly().cyclePortionOfMonthly(3000), 1400);
    expect(SalaryCyclePreference.monthly().cyclePortionOfMonthly(3000), 3000);
  });
}
