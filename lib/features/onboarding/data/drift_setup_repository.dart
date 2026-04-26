import 'package:drift/drift.dart';

import '../../../core/data/local/app_database.dart';
import '../domain/salary_cycle.dart';
import '../domain/setup_profile.dart';
import '../domain/setup_repository.dart';

class DriftSetupRepository implements SetupRepository {
  const DriftSetupRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<SetupProfile?> watchProfile() {
    return _database
        .select(_database.setupProfiles)
        .watchSingleOrNull()
        .asyncMap((row) async {
          if (row == null) {
            return null;
          }

          final commitments = await _loadCommitments();
          return _mapProfile(row, commitments);
        });
  }

  @override
  Future<SetupProfile?> loadProfile() async {
    final row = await _database
        .select(_database.setupProfiles)
        .getSingleOrNull();
    if (row == null) {
      return null;
    }

    final commitments = await _loadCommitments();
    return _mapProfile(row, commitments);
  }

  @override
  Future<bool> hasCompletedSetup() async {
    return await loadProfile() != null;
  }

  @override
  Future<void> saveProfile(SetupProfile profile) async {
    final now = DateTime.now();

    await _database.transaction(() async {
      await _database
          .into(_database.setupProfiles)
          .insertOnConflictUpdate(
            SetupProfilesCompanion(
              id: const Value(1),
              monthlyIncome: Value(profile.monthlyIncome),
              salaryCycleStartDay: Value(profile.salaryCycleStartDay),
              salaryCycleType: Value(profile.salaryCycle.type.name),
              salaryCycleAnchorDate: Value(profile.salaryCycle.anchorDate),
              savingsGoalTargetAmount: Value(profile.savingsGoalTargetAmount),
              monthlyPlannedSaving: Value(profile.monthlyPlannedSaving),
              reminderEnabled: Value(profile.reminder.enabled),
              reminderMinutesSinceMidnight: Value(
                profile.reminder.minutesSinceMidnight,
              ),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      await _database.delete(_database.fixedCommitmentRows).go();

      for (final commitment in profile.commitments) {
        await _database
            .into(_database.fixedCommitmentRows)
            .insert(
              FixedCommitmentRowsCompanion.insert(
                name: commitment.name.trim(),
                amount: commitment.amount,
              ),
            );
      }
    });
  }

  Future<List<FixedCommitmentRow>> _loadCommitments() {
    return (_database.select(
      _database.fixedCommitmentRows,
    )..orderBy([(row) => OrderingTerm.asc(row.id)])).get();
  }

  SetupProfile _mapProfile(
    SetupProfileRow row,
    List<FixedCommitmentRow> commitments,
  ) {
    return SetupProfile(
      monthlyIncome: row.monthlyIncome,
      salaryCycleStartDay: row.salaryCycleStartDay,
      salaryCycle: SalaryCyclePreference(
        type: _cycleType(row.salaryCycleType),
        monthlyStartDay: row.salaryCycleStartDay,
        anchorDate: row.salaryCycleAnchorDate ?? DateTime.now(),
      ),
      commitments: commitments
          .map((item) => FixedCommitment(name: item.name, amount: item.amount))
          .toList(growable: false),
      savingsGoalTargetAmount: row.savingsGoalTargetAmount,
      monthlyPlannedSaving: row.monthlyPlannedSaving,
      reminder: ReminderPreference(
        enabled: row.reminderEnabled,
        minutesSinceMidnight: row.reminderMinutesSinceMidnight,
      ),
    );
  }

  SalaryCycleType _cycleType(String value) {
    return SalaryCycleType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => SalaryCycleType.monthly,
    );
  }
}
