import 'package:drift/drift.dart';

part 'app_database.g.dart';

@DataClassName('SetupProfileRow')
class SetupProfiles extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  RealColumn get monthlyIncome => real()();
  IntColumn get salaryCycleStartDay => integer()();
  TextColumn get salaryCycleType =>
      text().withDefault(const Constant('monthly'))();
  DateTimeColumn get salaryCycleAnchorDate => dateTime().nullable()();
  RealColumn get savingsGoalTargetAmount => real()();
  RealColumn get monthlyPlannedSaving => real()();
  BoolColumn get reminderEnabled => boolean()();
  IntColumn get reminderMinutesSinceMidnight => integer()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('FixedCommitmentRow')
class FixedCommitmentRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  RealColumn get amount => real()();
}

@DataClassName('ExpenseEntryRow')
class ExpenseEntryRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get amount => real()();
  TextColumn get category => text().withLength(min: 1, max: 80)();
  TextColumn get description => text().withDefault(const Constant(''))();
  DateTimeColumn get spentAt => dateTime()();
  TextColumn get source => text().withLength(min: 1, max: 16)();
  TextColumn get transcript => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  String get tableName => 'expense_entries';
}

@DataClassName('ExpenseCategoryRow')
class ExpenseCategoryRows extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  BoolColumn get isDefault => boolean()();
  BoolColumn get isEnabled => boolean()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  String get tableName => 'expense_categories';
}

@DataClassName('SavingsGoalRow')
class SavingsGoalRows extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  RealColumn get targetAmount => real()();
  RealColumn get currentSavedAmount => real()();
  RealColumn get monthlyPlannedSaving => real()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get targetDate => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  String get tableName => 'savings_goals';
}

@DataClassName('NotificationPreferenceRow')
class NotificationPreferenceRows extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  BoolColumn get dailyReminderEnabled => boolean()();
  IntColumn get dailyReminderMinutesSinceMidnight => integer()();
  BoolColumn get budgetWarningEnabled => boolean()();
  DateTimeColumn get lastBudgetWarningShownAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  String get tableName => 'notification_preferences';
}

@DataClassName('NotificationRecordRow')
class NotificationRecordRows extends Table {
  TextColumn get id => text()();
  TextColumn get type => text().withLength(min: 1, max: 32)();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  TextColumn get body => text().withDefault(const Constant(''))();
  TextColumn get payload => text().withDefault(const Constant(''))();
  DateTimeColumn get scheduledFor => dateTime().nullable()();
  DateTimeColumn get deliveredAt => dateTime().nullable()();
  DateTimeColumn get openedAt => dateTime().nullable()();
  TextColumn get status => text().withLength(min: 1, max: 32)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  String get tableName => 'notification_records';
}

@DriftDatabase(
  tables: [
    SetupProfiles,
    FixedCommitmentRows,
    ExpenseEntryRows,
    ExpenseCategoryRows,
    SavingsGoalRows,
    NotificationPreferenceRows,
    NotificationRecordRows,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (migrator) => migrator.createAll(),
      onUpgrade: (migrator, from, to) async {
        if (from < 2) {
          await migrator.createTable(expenseEntryRows);
        }
        if (from < 3) {
          await migrator.createTable(savingsGoalRows);
        }
        if (from < 4) {
          await migrator.createTable(notificationPreferenceRows);
        }
        if (from < 5) {
          await migrator.addColumn(
            setupProfiles,
            setupProfiles.salaryCycleType,
          );
          await migrator.addColumn(
            setupProfiles,
            setupProfiles.salaryCycleAnchorDate,
          );
          await migrator.createTable(expenseCategoryRows);
          await migrator.createTable(notificationRecordRows);
        }
      },
    );
  }
}
