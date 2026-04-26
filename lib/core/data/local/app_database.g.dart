// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SetupProfilesTable extends SetupProfiles
    with TableInfo<$SetupProfilesTable, SetupProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SetupProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _monthlyIncomeMeta = const VerificationMeta(
    'monthlyIncome',
  );
  @override
  late final GeneratedColumn<double> monthlyIncome = GeneratedColumn<double>(
    'monthly_income',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _salaryCycleStartDayMeta =
      const VerificationMeta('salaryCycleStartDay');
  @override
  late final GeneratedColumn<int> salaryCycleStartDay = GeneratedColumn<int>(
    'salary_cycle_start_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _salaryCycleTypeMeta = const VerificationMeta(
    'salaryCycleType',
  );
  @override
  late final GeneratedColumn<String> salaryCycleType = GeneratedColumn<String>(
    'salary_cycle_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('monthly'),
  );
  static const VerificationMeta _salaryCycleAnchorDateMeta =
      const VerificationMeta('salaryCycleAnchorDate');
  @override
  late final GeneratedColumn<DateTime> salaryCycleAnchorDate =
      GeneratedColumn<DateTime>(
        'salary_cycle_anchor_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _savingsGoalTargetAmountMeta =
      const VerificationMeta('savingsGoalTargetAmount');
  @override
  late final GeneratedColumn<double> savingsGoalTargetAmount =
      GeneratedColumn<double>(
        'savings_goal_target_amount',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _monthlyPlannedSavingMeta =
      const VerificationMeta('monthlyPlannedSaving');
  @override
  late final GeneratedColumn<double> monthlyPlannedSaving =
      GeneratedColumn<double>(
        'monthly_planned_saving',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _reminderMinutesSinceMidnightMeta =
      const VerificationMeta('reminderMinutesSinceMidnight');
  @override
  late final GeneratedColumn<int> reminderMinutesSinceMidnight =
      GeneratedColumn<int>(
        'reminder_minutes_since_midnight',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    monthlyIncome,
    salaryCycleStartDay,
    salaryCycleType,
    salaryCycleAnchorDate,
    savingsGoalTargetAmount,
    monthlyPlannedSaving,
    reminderEnabled,
    reminderMinutesSinceMidnight,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'setup_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<SetupProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('monthly_income')) {
      context.handle(
        _monthlyIncomeMeta,
        monthlyIncome.isAcceptableOrUnknown(
          data['monthly_income']!,
          _monthlyIncomeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyIncomeMeta);
    }
    if (data.containsKey('salary_cycle_start_day')) {
      context.handle(
        _salaryCycleStartDayMeta,
        salaryCycleStartDay.isAcceptableOrUnknown(
          data['salary_cycle_start_day']!,
          _salaryCycleStartDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_salaryCycleStartDayMeta);
    }
    if (data.containsKey('salary_cycle_type')) {
      context.handle(
        _salaryCycleTypeMeta,
        salaryCycleType.isAcceptableOrUnknown(
          data['salary_cycle_type']!,
          _salaryCycleTypeMeta,
        ),
      );
    }
    if (data.containsKey('salary_cycle_anchor_date')) {
      context.handle(
        _salaryCycleAnchorDateMeta,
        salaryCycleAnchorDate.isAcceptableOrUnknown(
          data['salary_cycle_anchor_date']!,
          _salaryCycleAnchorDateMeta,
        ),
      );
    }
    if (data.containsKey('savings_goal_target_amount')) {
      context.handle(
        _savingsGoalTargetAmountMeta,
        savingsGoalTargetAmount.isAcceptableOrUnknown(
          data['savings_goal_target_amount']!,
          _savingsGoalTargetAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_savingsGoalTargetAmountMeta);
    }
    if (data.containsKey('monthly_planned_saving')) {
      context.handle(
        _monthlyPlannedSavingMeta,
        monthlyPlannedSaving.isAcceptableOrUnknown(
          data['monthly_planned_saving']!,
          _monthlyPlannedSavingMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyPlannedSavingMeta);
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderEnabledMeta);
    }
    if (data.containsKey('reminder_minutes_since_midnight')) {
      context.handle(
        _reminderMinutesSinceMidnightMeta,
        reminderMinutesSinceMidnight.isAcceptableOrUnknown(
          data['reminder_minutes_since_midnight']!,
          _reminderMinutesSinceMidnightMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderMinutesSinceMidnightMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SetupProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SetupProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthlyIncome: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monthly_income'],
      )!,
      salaryCycleStartDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}salary_cycle_start_day'],
      )!,
      salaryCycleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}salary_cycle_type'],
      )!,
      salaryCycleAnchorDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}salary_cycle_anchor_date'],
      ),
      savingsGoalTargetAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}savings_goal_target_amount'],
      )!,
      monthlyPlannedSaving: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monthly_planned_saving'],
      )!,
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      reminderMinutesSinceMidnight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minutes_since_midnight'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SetupProfilesTable createAlias(String alias) {
    return $SetupProfilesTable(attachedDatabase, alias);
  }
}

class SetupProfileRow extends DataClass implements Insertable<SetupProfileRow> {
  final int id;
  final double monthlyIncome;
  final int salaryCycleStartDay;
  final String salaryCycleType;
  final DateTime? salaryCycleAnchorDate;
  final double savingsGoalTargetAmount;
  final double monthlyPlannedSaving;
  final bool reminderEnabled;
  final int reminderMinutesSinceMidnight;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SetupProfileRow({
    required this.id,
    required this.monthlyIncome,
    required this.salaryCycleStartDay,
    required this.salaryCycleType,
    this.salaryCycleAnchorDate,
    required this.savingsGoalTargetAmount,
    required this.monthlyPlannedSaving,
    required this.reminderEnabled,
    required this.reminderMinutesSinceMidnight,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['monthly_income'] = Variable<double>(monthlyIncome);
    map['salary_cycle_start_day'] = Variable<int>(salaryCycleStartDay);
    map['salary_cycle_type'] = Variable<String>(salaryCycleType);
    if (!nullToAbsent || salaryCycleAnchorDate != null) {
      map['salary_cycle_anchor_date'] = Variable<DateTime>(
        salaryCycleAnchorDate,
      );
    }
    map['savings_goal_target_amount'] = Variable<double>(
      savingsGoalTargetAmount,
    );
    map['monthly_planned_saving'] = Variable<double>(monthlyPlannedSaving);
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    map['reminder_minutes_since_midnight'] = Variable<int>(
      reminderMinutesSinceMidnight,
    );
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SetupProfilesCompanion toCompanion(bool nullToAbsent) {
    return SetupProfilesCompanion(
      id: Value(id),
      monthlyIncome: Value(monthlyIncome),
      salaryCycleStartDay: Value(salaryCycleStartDay),
      salaryCycleType: Value(salaryCycleType),
      salaryCycleAnchorDate: salaryCycleAnchorDate == null && nullToAbsent
          ? const Value.absent()
          : Value(salaryCycleAnchorDate),
      savingsGoalTargetAmount: Value(savingsGoalTargetAmount),
      monthlyPlannedSaving: Value(monthlyPlannedSaving),
      reminderEnabled: Value(reminderEnabled),
      reminderMinutesSinceMidnight: Value(reminderMinutesSinceMidnight),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SetupProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SetupProfileRow(
      id: serializer.fromJson<int>(json['id']),
      monthlyIncome: serializer.fromJson<double>(json['monthlyIncome']),
      salaryCycleStartDay: serializer.fromJson<int>(
        json['salaryCycleStartDay'],
      ),
      salaryCycleType: serializer.fromJson<String>(json['salaryCycleType']),
      salaryCycleAnchorDate: serializer.fromJson<DateTime?>(
        json['salaryCycleAnchorDate'],
      ),
      savingsGoalTargetAmount: serializer.fromJson<double>(
        json['savingsGoalTargetAmount'],
      ),
      monthlyPlannedSaving: serializer.fromJson<double>(
        json['monthlyPlannedSaving'],
      ),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      reminderMinutesSinceMidnight: serializer.fromJson<int>(
        json['reminderMinutesSinceMidnight'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthlyIncome': serializer.toJson<double>(monthlyIncome),
      'salaryCycleStartDay': serializer.toJson<int>(salaryCycleStartDay),
      'salaryCycleType': serializer.toJson<String>(salaryCycleType),
      'salaryCycleAnchorDate': serializer.toJson<DateTime?>(
        salaryCycleAnchorDate,
      ),
      'savingsGoalTargetAmount': serializer.toJson<double>(
        savingsGoalTargetAmount,
      ),
      'monthlyPlannedSaving': serializer.toJson<double>(monthlyPlannedSaving),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'reminderMinutesSinceMidnight': serializer.toJson<int>(
        reminderMinutesSinceMidnight,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SetupProfileRow copyWith({
    int? id,
    double? monthlyIncome,
    int? salaryCycleStartDay,
    String? salaryCycleType,
    Value<DateTime?> salaryCycleAnchorDate = const Value.absent(),
    double? savingsGoalTargetAmount,
    double? monthlyPlannedSaving,
    bool? reminderEnabled,
    int? reminderMinutesSinceMidnight,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SetupProfileRow(
    id: id ?? this.id,
    monthlyIncome: monthlyIncome ?? this.monthlyIncome,
    salaryCycleStartDay: salaryCycleStartDay ?? this.salaryCycleStartDay,
    salaryCycleType: salaryCycleType ?? this.salaryCycleType,
    salaryCycleAnchorDate: salaryCycleAnchorDate.present
        ? salaryCycleAnchorDate.value
        : this.salaryCycleAnchorDate,
    savingsGoalTargetAmount:
        savingsGoalTargetAmount ?? this.savingsGoalTargetAmount,
    monthlyPlannedSaving: monthlyPlannedSaving ?? this.monthlyPlannedSaving,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderMinutesSinceMidnight:
        reminderMinutesSinceMidnight ?? this.reminderMinutesSinceMidnight,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SetupProfileRow copyWithCompanion(SetupProfilesCompanion data) {
    return SetupProfileRow(
      id: data.id.present ? data.id.value : this.id,
      monthlyIncome: data.monthlyIncome.present
          ? data.monthlyIncome.value
          : this.monthlyIncome,
      salaryCycleStartDay: data.salaryCycleStartDay.present
          ? data.salaryCycleStartDay.value
          : this.salaryCycleStartDay,
      salaryCycleType: data.salaryCycleType.present
          ? data.salaryCycleType.value
          : this.salaryCycleType,
      salaryCycleAnchorDate: data.salaryCycleAnchorDate.present
          ? data.salaryCycleAnchorDate.value
          : this.salaryCycleAnchorDate,
      savingsGoalTargetAmount: data.savingsGoalTargetAmount.present
          ? data.savingsGoalTargetAmount.value
          : this.savingsGoalTargetAmount,
      monthlyPlannedSaving: data.monthlyPlannedSaving.present
          ? data.monthlyPlannedSaving.value
          : this.monthlyPlannedSaving,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderMinutesSinceMidnight: data.reminderMinutesSinceMidnight.present
          ? data.reminderMinutesSinceMidnight.value
          : this.reminderMinutesSinceMidnight,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SetupProfileRow(')
          ..write('id: $id, ')
          ..write('monthlyIncome: $monthlyIncome, ')
          ..write('salaryCycleStartDay: $salaryCycleStartDay, ')
          ..write('salaryCycleType: $salaryCycleType, ')
          ..write('salaryCycleAnchorDate: $salaryCycleAnchorDate, ')
          ..write('savingsGoalTargetAmount: $savingsGoalTargetAmount, ')
          ..write('monthlyPlannedSaving: $monthlyPlannedSaving, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write(
            'reminderMinutesSinceMidnight: $reminderMinutesSinceMidnight, ',
          )
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    monthlyIncome,
    salaryCycleStartDay,
    salaryCycleType,
    salaryCycleAnchorDate,
    savingsGoalTargetAmount,
    monthlyPlannedSaving,
    reminderEnabled,
    reminderMinutesSinceMidnight,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SetupProfileRow &&
          other.id == this.id &&
          other.monthlyIncome == this.monthlyIncome &&
          other.salaryCycleStartDay == this.salaryCycleStartDay &&
          other.salaryCycleType == this.salaryCycleType &&
          other.salaryCycleAnchorDate == this.salaryCycleAnchorDate &&
          other.savingsGoalTargetAmount == this.savingsGoalTargetAmount &&
          other.monthlyPlannedSaving == this.monthlyPlannedSaving &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderMinutesSinceMidnight ==
              this.reminderMinutesSinceMidnight &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SetupProfilesCompanion extends UpdateCompanion<SetupProfileRow> {
  final Value<int> id;
  final Value<double> monthlyIncome;
  final Value<int> salaryCycleStartDay;
  final Value<String> salaryCycleType;
  final Value<DateTime?> salaryCycleAnchorDate;
  final Value<double> savingsGoalTargetAmount;
  final Value<double> monthlyPlannedSaving;
  final Value<bool> reminderEnabled;
  final Value<int> reminderMinutesSinceMidnight;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SetupProfilesCompanion({
    this.id = const Value.absent(),
    this.monthlyIncome = const Value.absent(),
    this.salaryCycleStartDay = const Value.absent(),
    this.salaryCycleType = const Value.absent(),
    this.salaryCycleAnchorDate = const Value.absent(),
    this.savingsGoalTargetAmount = const Value.absent(),
    this.monthlyPlannedSaving = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderMinutesSinceMidnight = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SetupProfilesCompanion.insert({
    this.id = const Value.absent(),
    required double monthlyIncome,
    required int salaryCycleStartDay,
    this.salaryCycleType = const Value.absent(),
    this.salaryCycleAnchorDate = const Value.absent(),
    required double savingsGoalTargetAmount,
    required double monthlyPlannedSaving,
    required bool reminderEnabled,
    required int reminderMinutesSinceMidnight,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : monthlyIncome = Value(monthlyIncome),
       salaryCycleStartDay = Value(salaryCycleStartDay),
       savingsGoalTargetAmount = Value(savingsGoalTargetAmount),
       monthlyPlannedSaving = Value(monthlyPlannedSaving),
       reminderEnabled = Value(reminderEnabled),
       reminderMinutesSinceMidnight = Value(reminderMinutesSinceMidnight),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SetupProfileRow> custom({
    Expression<int>? id,
    Expression<double>? monthlyIncome,
    Expression<int>? salaryCycleStartDay,
    Expression<String>? salaryCycleType,
    Expression<DateTime>? salaryCycleAnchorDate,
    Expression<double>? savingsGoalTargetAmount,
    Expression<double>? monthlyPlannedSaving,
    Expression<bool>? reminderEnabled,
    Expression<int>? reminderMinutesSinceMidnight,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthlyIncome != null) 'monthly_income': monthlyIncome,
      if (salaryCycleStartDay != null)
        'salary_cycle_start_day': salaryCycleStartDay,
      if (salaryCycleType != null) 'salary_cycle_type': salaryCycleType,
      if (salaryCycleAnchorDate != null)
        'salary_cycle_anchor_date': salaryCycleAnchorDate,
      if (savingsGoalTargetAmount != null)
        'savings_goal_target_amount': savingsGoalTargetAmount,
      if (monthlyPlannedSaving != null)
        'monthly_planned_saving': monthlyPlannedSaving,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderMinutesSinceMidnight != null)
        'reminder_minutes_since_midnight': reminderMinutesSinceMidnight,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SetupProfilesCompanion copyWith({
    Value<int>? id,
    Value<double>? monthlyIncome,
    Value<int>? salaryCycleStartDay,
    Value<String>? salaryCycleType,
    Value<DateTime?>? salaryCycleAnchorDate,
    Value<double>? savingsGoalTargetAmount,
    Value<double>? monthlyPlannedSaving,
    Value<bool>? reminderEnabled,
    Value<int>? reminderMinutesSinceMidnight,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return SetupProfilesCompanion(
      id: id ?? this.id,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      salaryCycleStartDay: salaryCycleStartDay ?? this.salaryCycleStartDay,
      salaryCycleType: salaryCycleType ?? this.salaryCycleType,
      salaryCycleAnchorDate:
          salaryCycleAnchorDate ?? this.salaryCycleAnchorDate,
      savingsGoalTargetAmount:
          savingsGoalTargetAmount ?? this.savingsGoalTargetAmount,
      monthlyPlannedSaving: monthlyPlannedSaving ?? this.monthlyPlannedSaving,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderMinutesSinceMidnight:
          reminderMinutesSinceMidnight ?? this.reminderMinutesSinceMidnight,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthlyIncome.present) {
      map['monthly_income'] = Variable<double>(monthlyIncome.value);
    }
    if (salaryCycleStartDay.present) {
      map['salary_cycle_start_day'] = Variable<int>(salaryCycleStartDay.value);
    }
    if (salaryCycleType.present) {
      map['salary_cycle_type'] = Variable<String>(salaryCycleType.value);
    }
    if (salaryCycleAnchorDate.present) {
      map['salary_cycle_anchor_date'] = Variable<DateTime>(
        salaryCycleAnchorDate.value,
      );
    }
    if (savingsGoalTargetAmount.present) {
      map['savings_goal_target_amount'] = Variable<double>(
        savingsGoalTargetAmount.value,
      );
    }
    if (monthlyPlannedSaving.present) {
      map['monthly_planned_saving'] = Variable<double>(
        monthlyPlannedSaving.value,
      );
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (reminderMinutesSinceMidnight.present) {
      map['reminder_minutes_since_midnight'] = Variable<int>(
        reminderMinutesSinceMidnight.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SetupProfilesCompanion(')
          ..write('id: $id, ')
          ..write('monthlyIncome: $monthlyIncome, ')
          ..write('salaryCycleStartDay: $salaryCycleStartDay, ')
          ..write('salaryCycleType: $salaryCycleType, ')
          ..write('salaryCycleAnchorDate: $salaryCycleAnchorDate, ')
          ..write('savingsGoalTargetAmount: $savingsGoalTargetAmount, ')
          ..write('monthlyPlannedSaving: $monthlyPlannedSaving, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write(
            'reminderMinutesSinceMidnight: $reminderMinutesSinceMidnight, ',
          )
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $FixedCommitmentRowsTable extends FixedCommitmentRows
    with TableInfo<$FixedCommitmentRowsTable, FixedCommitmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FixedCommitmentRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fixed_commitment_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<FixedCommitmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FixedCommitmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FixedCommitmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $FixedCommitmentRowsTable createAlias(String alias) {
    return $FixedCommitmentRowsTable(attachedDatabase, alias);
  }
}

class FixedCommitmentRow extends DataClass
    implements Insertable<FixedCommitmentRow> {
  final int id;
  final String name;
  final double amount;
  const FixedCommitmentRow({
    required this.id,
    required this.name,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['amount'] = Variable<double>(amount);
    return map;
  }

  FixedCommitmentRowsCompanion toCompanion(bool nullToAbsent) {
    return FixedCommitmentRowsCompanion(
      id: Value(id),
      name: Value(name),
      amount: Value(amount),
    );
  }

  factory FixedCommitmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FixedCommitmentRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<double>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<double>(amount),
    };
  }

  FixedCommitmentRow copyWith({int? id, String? name, double? amount}) =>
      FixedCommitmentRow(
        id: id ?? this.id,
        name: name ?? this.name,
        amount: amount ?? this.amount,
      );
  FixedCommitmentRow copyWithCompanion(FixedCommitmentRowsCompanion data) {
    return FixedCommitmentRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FixedCommitmentRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FixedCommitmentRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.amount == this.amount);
}

class FixedCommitmentRowsCompanion extends UpdateCompanion<FixedCommitmentRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<double> amount;
  const FixedCommitmentRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
  });
  FixedCommitmentRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required double amount,
  }) : name = Value(name),
       amount = Value(amount);
  static Insertable<FixedCommitmentRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<double>? amount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
    });
  }

  FixedCommitmentRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<double>? amount,
  }) {
    return FixedCommitmentRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FixedCommitmentRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }
}

class $ExpenseEntryRowsTable extends ExpenseEntryRows
    with TableInfo<$ExpenseEntryRowsTable, ExpenseEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseEntryRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _spentAtMeta = const VerificationMeta(
    'spentAt',
  );
  @override
  late final GeneratedColumn<DateTime> spentAt = GeneratedColumn<DateTime>(
    'spent_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 16,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transcriptMeta = const VerificationMeta(
    'transcript',
  );
  @override
  late final GeneratedColumn<String> transcript = GeneratedColumn<String>(
    'transcript',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amount,
    category,
    description,
    spentAt,
    source,
    transcript,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('spent_at')) {
      context.handle(
        _spentAtMeta,
        spentAt.isAcceptableOrUnknown(data['spent_at']!, _spentAtMeta),
      );
    } else if (isInserting) {
      context.missing(_spentAtMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('transcript')) {
      context.handle(
        _transcriptMeta,
        transcript.isAcceptableOrUnknown(data['transcript']!, _transcriptMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      spentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}spent_at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      transcript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcript'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ExpenseEntryRowsTable createAlias(String alias) {
    return $ExpenseEntryRowsTable(attachedDatabase, alias);
  }
}

class ExpenseEntryRow extends DataClass implements Insertable<ExpenseEntryRow> {
  final int id;
  final double amount;
  final String category;
  final String description;
  final DateTime spentAt;
  final String source;
  final String transcript;
  final DateTime createdAt;
  const ExpenseEntryRow({
    required this.id,
    required this.amount,
    required this.category,
    required this.description,
    required this.spentAt,
    required this.source,
    required this.transcript,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount'] = Variable<double>(amount);
    map['category'] = Variable<String>(category);
    map['description'] = Variable<String>(description);
    map['spent_at'] = Variable<DateTime>(spentAt);
    map['source'] = Variable<String>(source);
    map['transcript'] = Variable<String>(transcript);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ExpenseEntryRowsCompanion toCompanion(bool nullToAbsent) {
    return ExpenseEntryRowsCompanion(
      id: Value(id),
      amount: Value(amount),
      category: Value(category),
      description: Value(description),
      spentAt: Value(spentAt),
      source: Value(source),
      transcript: Value(transcript),
      createdAt: Value(createdAt),
    );
  }

  factory ExpenseEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseEntryRow(
      id: serializer.fromJson<int>(json['id']),
      amount: serializer.fromJson<double>(json['amount']),
      category: serializer.fromJson<String>(json['category']),
      description: serializer.fromJson<String>(json['description']),
      spentAt: serializer.fromJson<DateTime>(json['spentAt']),
      source: serializer.fromJson<String>(json['source']),
      transcript: serializer.fromJson<String>(json['transcript']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amount': serializer.toJson<double>(amount),
      'category': serializer.toJson<String>(category),
      'description': serializer.toJson<String>(description),
      'spentAt': serializer.toJson<DateTime>(spentAt),
      'source': serializer.toJson<String>(source),
      'transcript': serializer.toJson<String>(transcript),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ExpenseEntryRow copyWith({
    int? id,
    double? amount,
    String? category,
    String? description,
    DateTime? spentAt,
    String? source,
    String? transcript,
    DateTime? createdAt,
  }) => ExpenseEntryRow(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    description: description ?? this.description,
    spentAt: spentAt ?? this.spentAt,
    source: source ?? this.source,
    transcript: transcript ?? this.transcript,
    createdAt: createdAt ?? this.createdAt,
  );
  ExpenseEntryRow copyWithCompanion(ExpenseEntryRowsCompanion data) {
    return ExpenseEntryRow(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      category: data.category.present ? data.category.value : this.category,
      description: data.description.present
          ? data.description.value
          : this.description,
      spentAt: data.spentAt.present ? data.spentAt.value : this.spentAt,
      source: data.source.present ? data.source.value : this.source,
      transcript: data.transcript.present
          ? data.transcript.value
          : this.transcript,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseEntryRow(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('category: $category, ')
          ..write('description: $description, ')
          ..write('spentAt: $spentAt, ')
          ..write('source: $source, ')
          ..write('transcript: $transcript, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    amount,
    category,
    description,
    spentAt,
    source,
    transcript,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseEntryRow &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.category == this.category &&
          other.description == this.description &&
          other.spentAt == this.spentAt &&
          other.source == this.source &&
          other.transcript == this.transcript &&
          other.createdAt == this.createdAt);
}

class ExpenseEntryRowsCompanion extends UpdateCompanion<ExpenseEntryRow> {
  final Value<int> id;
  final Value<double> amount;
  final Value<String> category;
  final Value<String> description;
  final Value<DateTime> spentAt;
  final Value<String> source;
  final Value<String> transcript;
  final Value<DateTime> createdAt;
  const ExpenseEntryRowsCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.category = const Value.absent(),
    this.description = const Value.absent(),
    this.spentAt = const Value.absent(),
    this.source = const Value.absent(),
    this.transcript = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ExpenseEntryRowsCompanion.insert({
    this.id = const Value.absent(),
    required double amount,
    required String category,
    this.description = const Value.absent(),
    required DateTime spentAt,
    required String source,
    this.transcript = const Value.absent(),
    required DateTime createdAt,
  }) : amount = Value(amount),
       category = Value(category),
       spentAt = Value(spentAt),
       source = Value(source),
       createdAt = Value(createdAt);
  static Insertable<ExpenseEntryRow> custom({
    Expression<int>? id,
    Expression<double>? amount,
    Expression<String>? category,
    Expression<String>? description,
    Expression<DateTime>? spentAt,
    Expression<String>? source,
    Expression<String>? transcript,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (category != null) 'category': category,
      if (description != null) 'description': description,
      if (spentAt != null) 'spent_at': spentAt,
      if (source != null) 'source': source,
      if (transcript != null) 'transcript': transcript,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ExpenseEntryRowsCompanion copyWith({
    Value<int>? id,
    Value<double>? amount,
    Value<String>? category,
    Value<String>? description,
    Value<DateTime>? spentAt,
    Value<String>? source,
    Value<String>? transcript,
    Value<DateTime>? createdAt,
  }) {
    return ExpenseEntryRowsCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      description: description ?? this.description,
      spentAt: spentAt ?? this.spentAt,
      source: source ?? this.source,
      transcript: transcript ?? this.transcript,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (spentAt.present) {
      map['spent_at'] = Variable<DateTime>(spentAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (transcript.present) {
      map['transcript'] = Variable<String>(transcript.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseEntryRowsCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('category: $category, ')
          ..write('description: $description, ')
          ..write('spentAt: $spentAt, ')
          ..write('source: $source, ')
          ..write('transcript: $transcript, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ExpenseCategoryRowsTable extends ExpenseCategoryRows
    with TableInfo<$ExpenseCategoryRowsTable, ExpenseCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseCategoryRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    isDefault,
    isEnabled,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseCategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    } else if (isInserting) {
      context.missing(_isDefaultMeta);
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    } else if (isInserting) {
      context.missing(_isEnabledMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseCategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ExpenseCategoryRowsTable createAlias(String alias) {
    return $ExpenseCategoryRowsTable(attachedDatabase, alias);
  }
}

class ExpenseCategoryRow extends DataClass
    implements Insertable<ExpenseCategoryRow> {
  final String id;
  final String name;
  final bool isDefault;
  final bool isEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ExpenseCategoryRow({
    required this.id,
    required this.name,
    required this.isDefault,
    required this.isEnabled,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['is_default'] = Variable<bool>(isDefault);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ExpenseCategoryRowsCompanion toCompanion(bool nullToAbsent) {
    return ExpenseCategoryRowsCompanion(
      id: Value(id),
      name: Value(name),
      isDefault: Value(isDefault),
      isEnabled: Value(isEnabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ExpenseCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseCategoryRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'isDefault': serializer.toJson<bool>(isDefault),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ExpenseCategoryRow copyWith({
    String? id,
    String? name,
    bool? isDefault,
    bool? isEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ExpenseCategoryRow(
    id: id ?? this.id,
    name: name ?? this.name,
    isDefault: isDefault ?? this.isDefault,
    isEnabled: isEnabled ?? this.isEnabled,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ExpenseCategoryRow copyWithCompanion(ExpenseCategoryRowsCompanion data) {
    return ExpenseCategoryRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoryRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isDefault: $isDefault, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, isDefault, isEnabled, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseCategoryRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.isDefault == this.isDefault &&
          other.isEnabled == this.isEnabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ExpenseCategoryRowsCompanion extends UpdateCompanion<ExpenseCategoryRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<bool> isDefault;
  final Value<bool> isEnabled;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ExpenseCategoryRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpenseCategoryRowsCompanion.insert({
    required String id,
    required String name,
    required bool isDefault,
    required bool isEnabled,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       isDefault = Value(isDefault),
       isEnabled = Value(isEnabled),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ExpenseCategoryRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<bool>? isDefault,
    Expression<bool>? isEnabled,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isDefault != null) 'is_default': isDefault,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpenseCategoryRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<bool>? isDefault,
    Value<bool>? isEnabled,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ExpenseCategoryRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isDefault: isDefault ?? this.isDefault,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoryRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isDefault: $isDefault, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavingsGoalRowsTable extends SavingsGoalRows
    with TableInfo<$SavingsGoalRowsTable, SavingsGoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavingsGoalRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _targetAmountMeta = const VerificationMeta(
    'targetAmount',
  );
  @override
  late final GeneratedColumn<double> targetAmount = GeneratedColumn<double>(
    'target_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentSavedAmountMeta =
      const VerificationMeta('currentSavedAmount');
  @override
  late final GeneratedColumn<double> currentSavedAmount =
      GeneratedColumn<double>(
        'current_saved_amount',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _monthlyPlannedSavingMeta =
      const VerificationMeta('monthlyPlannedSaving');
  @override
  late final GeneratedColumn<double> monthlyPlannedSaving =
      GeneratedColumn<double>(
        'monthly_planned_saving',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<DateTime> targetDate = GeneratedColumn<DateTime>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    targetAmount,
    currentSavedAmount,
    monthlyPlannedSaving,
    startDate,
    targetDate,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'savings_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavingsGoalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('target_amount')) {
      context.handle(
        _targetAmountMeta,
        targetAmount.isAcceptableOrUnknown(
          data['target_amount']!,
          _targetAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetAmountMeta);
    }
    if (data.containsKey('current_saved_amount')) {
      context.handle(
        _currentSavedAmountMeta,
        currentSavedAmount.isAcceptableOrUnknown(
          data['current_saved_amount']!,
          _currentSavedAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentSavedAmountMeta);
    }
    if (data.containsKey('monthly_planned_saving')) {
      context.handle(
        _monthlyPlannedSavingMeta,
        monthlyPlannedSaving.isAcceptableOrUnknown(
          data['monthly_planned_saving']!,
          _monthlyPlannedSavingMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyPlannedSavingMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavingsGoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavingsGoalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      targetAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_amount'],
      )!,
      currentSavedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}current_saved_amount'],
      )!,
      monthlyPlannedSaving: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monthly_planned_saving'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}target_date'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SavingsGoalRowsTable createAlias(String alias) {
    return $SavingsGoalRowsTable(attachedDatabase, alias);
  }
}

class SavingsGoalRow extends DataClass implements Insertable<SavingsGoalRow> {
  final int id;
  final double targetAmount;
  final double currentSavedAmount;
  final double monthlyPlannedSaving;
  final DateTime startDate;
  final DateTime? targetDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SavingsGoalRow({
    required this.id,
    required this.targetAmount,
    required this.currentSavedAmount,
    required this.monthlyPlannedSaving,
    required this.startDate,
    this.targetDate,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['target_amount'] = Variable<double>(targetAmount);
    map['current_saved_amount'] = Variable<double>(currentSavedAmount);
    map['monthly_planned_saving'] = Variable<double>(monthlyPlannedSaving);
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<DateTime>(targetDate);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SavingsGoalRowsCompanion toCompanion(bool nullToAbsent) {
    return SavingsGoalRowsCompanion(
      id: Value(id),
      targetAmount: Value(targetAmount),
      currentSavedAmount: Value(currentSavedAmount),
      monthlyPlannedSaving: Value(monthlyPlannedSaving),
      startDate: Value(startDate),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SavingsGoalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavingsGoalRow(
      id: serializer.fromJson<int>(json['id']),
      targetAmount: serializer.fromJson<double>(json['targetAmount']),
      currentSavedAmount: serializer.fromJson<double>(
        json['currentSavedAmount'],
      ),
      monthlyPlannedSaving: serializer.fromJson<double>(
        json['monthlyPlannedSaving'],
      ),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      targetDate: serializer.fromJson<DateTime?>(json['targetDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'targetAmount': serializer.toJson<double>(targetAmount),
      'currentSavedAmount': serializer.toJson<double>(currentSavedAmount),
      'monthlyPlannedSaving': serializer.toJson<double>(monthlyPlannedSaving),
      'startDate': serializer.toJson<DateTime>(startDate),
      'targetDate': serializer.toJson<DateTime?>(targetDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SavingsGoalRow copyWith({
    int? id,
    double? targetAmount,
    double? currentSavedAmount,
    double? monthlyPlannedSaving,
    DateTime? startDate,
    Value<DateTime?> targetDate = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SavingsGoalRow(
    id: id ?? this.id,
    targetAmount: targetAmount ?? this.targetAmount,
    currentSavedAmount: currentSavedAmount ?? this.currentSavedAmount,
    monthlyPlannedSaving: monthlyPlannedSaving ?? this.monthlyPlannedSaving,
    startDate: startDate ?? this.startDate,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SavingsGoalRow copyWithCompanion(SavingsGoalRowsCompanion data) {
    return SavingsGoalRow(
      id: data.id.present ? data.id.value : this.id,
      targetAmount: data.targetAmount.present
          ? data.targetAmount.value
          : this.targetAmount,
      currentSavedAmount: data.currentSavedAmount.present
          ? data.currentSavedAmount.value
          : this.currentSavedAmount,
      monthlyPlannedSaving: data.monthlyPlannedSaving.present
          ? data.monthlyPlannedSaving.value
          : this.monthlyPlannedSaving,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavingsGoalRow(')
          ..write('id: $id, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('currentSavedAmount: $currentSavedAmount, ')
          ..write('monthlyPlannedSaving: $monthlyPlannedSaving, ')
          ..write('startDate: $startDate, ')
          ..write('targetDate: $targetDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    targetAmount,
    currentSavedAmount,
    monthlyPlannedSaving,
    startDate,
    targetDate,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavingsGoalRow &&
          other.id == this.id &&
          other.targetAmount == this.targetAmount &&
          other.currentSavedAmount == this.currentSavedAmount &&
          other.monthlyPlannedSaving == this.monthlyPlannedSaving &&
          other.startDate == this.startDate &&
          other.targetDate == this.targetDate &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SavingsGoalRowsCompanion extends UpdateCompanion<SavingsGoalRow> {
  final Value<int> id;
  final Value<double> targetAmount;
  final Value<double> currentSavedAmount;
  final Value<double> monthlyPlannedSaving;
  final Value<DateTime> startDate;
  final Value<DateTime?> targetDate;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SavingsGoalRowsCompanion({
    this.id = const Value.absent(),
    this.targetAmount = const Value.absent(),
    this.currentSavedAmount = const Value.absent(),
    this.monthlyPlannedSaving = const Value.absent(),
    this.startDate = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SavingsGoalRowsCompanion.insert({
    this.id = const Value.absent(),
    required double targetAmount,
    required double currentSavedAmount,
    required double monthlyPlannedSaving,
    required DateTime startDate,
    this.targetDate = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : targetAmount = Value(targetAmount),
       currentSavedAmount = Value(currentSavedAmount),
       monthlyPlannedSaving = Value(monthlyPlannedSaving),
       startDate = Value(startDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SavingsGoalRow> custom({
    Expression<int>? id,
    Expression<double>? targetAmount,
    Expression<double>? currentSavedAmount,
    Expression<double>? monthlyPlannedSaving,
    Expression<DateTime>? startDate,
    Expression<DateTime>? targetDate,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (targetAmount != null) 'target_amount': targetAmount,
      if (currentSavedAmount != null)
        'current_saved_amount': currentSavedAmount,
      if (monthlyPlannedSaving != null)
        'monthly_planned_saving': monthlyPlannedSaving,
      if (startDate != null) 'start_date': startDate,
      if (targetDate != null) 'target_date': targetDate,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SavingsGoalRowsCompanion copyWith({
    Value<int>? id,
    Value<double>? targetAmount,
    Value<double>? currentSavedAmount,
    Value<double>? monthlyPlannedSaving,
    Value<DateTime>? startDate,
    Value<DateTime?>? targetDate,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return SavingsGoalRowsCompanion(
      id: id ?? this.id,
      targetAmount: targetAmount ?? this.targetAmount,
      currentSavedAmount: currentSavedAmount ?? this.currentSavedAmount,
      monthlyPlannedSaving: monthlyPlannedSaving ?? this.monthlyPlannedSaving,
      startDate: startDate ?? this.startDate,
      targetDate: targetDate ?? this.targetDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (targetAmount.present) {
      map['target_amount'] = Variable<double>(targetAmount.value);
    }
    if (currentSavedAmount.present) {
      map['current_saved_amount'] = Variable<double>(currentSavedAmount.value);
    }
    if (monthlyPlannedSaving.present) {
      map['monthly_planned_saving'] = Variable<double>(
        monthlyPlannedSaving.value,
      );
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<DateTime>(targetDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavingsGoalRowsCompanion(')
          ..write('id: $id, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('currentSavedAmount: $currentSavedAmount, ')
          ..write('monthlyPlannedSaving: $monthlyPlannedSaving, ')
          ..write('startDate: $startDate, ')
          ..write('targetDate: $targetDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $NotificationPreferenceRowsTable extends NotificationPreferenceRows
    with
        TableInfo<$NotificationPreferenceRowsTable, NotificationPreferenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationPreferenceRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _dailyReminderEnabledMeta =
      const VerificationMeta('dailyReminderEnabled');
  @override
  late final GeneratedColumn<bool> dailyReminderEnabled = GeneratedColumn<bool>(
    'daily_reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("daily_reminder_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _dailyReminderMinutesSinceMidnightMeta =
      const VerificationMeta('dailyReminderMinutesSinceMidnight');
  @override
  late final GeneratedColumn<int> dailyReminderMinutesSinceMidnight =
      GeneratedColumn<int>(
        'daily_reminder_minutes_since_midnight',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _budgetWarningEnabledMeta =
      const VerificationMeta('budgetWarningEnabled');
  @override
  late final GeneratedColumn<bool> budgetWarningEnabled = GeneratedColumn<bool>(
    'budget_warning_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("budget_warning_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _lastBudgetWarningShownAtMeta =
      const VerificationMeta('lastBudgetWarningShownAt');
  @override
  late final GeneratedColumn<DateTime> lastBudgetWarningShownAt =
      GeneratedColumn<DateTime>(
        'last_budget_warning_shown_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dailyReminderEnabled,
    dailyReminderMinutesSinceMidnight,
    budgetWarningEnabled,
    lastBudgetWarningShownAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationPreferenceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('daily_reminder_enabled')) {
      context.handle(
        _dailyReminderEnabledMeta,
        dailyReminderEnabled.isAcceptableOrUnknown(
          data['daily_reminder_enabled']!,
          _dailyReminderEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyReminderEnabledMeta);
    }
    if (data.containsKey('daily_reminder_minutes_since_midnight')) {
      context.handle(
        _dailyReminderMinutesSinceMidnightMeta,
        dailyReminderMinutesSinceMidnight.isAcceptableOrUnknown(
          data['daily_reminder_minutes_since_midnight']!,
          _dailyReminderMinutesSinceMidnightMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyReminderMinutesSinceMidnightMeta);
    }
    if (data.containsKey('budget_warning_enabled')) {
      context.handle(
        _budgetWarningEnabledMeta,
        budgetWarningEnabled.isAcceptableOrUnknown(
          data['budget_warning_enabled']!,
          _budgetWarningEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_budgetWarningEnabledMeta);
    }
    if (data.containsKey('last_budget_warning_shown_at')) {
      context.handle(
        _lastBudgetWarningShownAtMeta,
        lastBudgetWarningShownAt.isAcceptableOrUnknown(
          data['last_budget_warning_shown_at']!,
          _lastBudgetWarningShownAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationPreferenceRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationPreferenceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dailyReminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}daily_reminder_enabled'],
      )!,
      dailyReminderMinutesSinceMidnight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_reminder_minutes_since_midnight'],
      )!,
      budgetWarningEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}budget_warning_enabled'],
      )!,
      lastBudgetWarningShownAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_budget_warning_shown_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NotificationPreferenceRowsTable createAlias(String alias) {
    return $NotificationPreferenceRowsTable(attachedDatabase, alias);
  }
}

class NotificationPreferenceRow extends DataClass
    implements Insertable<NotificationPreferenceRow> {
  final int id;
  final bool dailyReminderEnabled;
  final int dailyReminderMinutesSinceMidnight;
  final bool budgetWarningEnabled;
  final DateTime? lastBudgetWarningShownAt;
  final DateTime updatedAt;
  const NotificationPreferenceRow({
    required this.id,
    required this.dailyReminderEnabled,
    required this.dailyReminderMinutesSinceMidnight,
    required this.budgetWarningEnabled,
    this.lastBudgetWarningShownAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['daily_reminder_enabled'] = Variable<bool>(dailyReminderEnabled);
    map['daily_reminder_minutes_since_midnight'] = Variable<int>(
      dailyReminderMinutesSinceMidnight,
    );
    map['budget_warning_enabled'] = Variable<bool>(budgetWarningEnabled);
    if (!nullToAbsent || lastBudgetWarningShownAt != null) {
      map['last_budget_warning_shown_at'] = Variable<DateTime>(
        lastBudgetWarningShownAt,
      );
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NotificationPreferenceRowsCompanion toCompanion(bool nullToAbsent) {
    return NotificationPreferenceRowsCompanion(
      id: Value(id),
      dailyReminderEnabled: Value(dailyReminderEnabled),
      dailyReminderMinutesSinceMidnight: Value(
        dailyReminderMinutesSinceMidnight,
      ),
      budgetWarningEnabled: Value(budgetWarningEnabled),
      lastBudgetWarningShownAt: lastBudgetWarningShownAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBudgetWarningShownAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory NotificationPreferenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationPreferenceRow(
      id: serializer.fromJson<int>(json['id']),
      dailyReminderEnabled: serializer.fromJson<bool>(
        json['dailyReminderEnabled'],
      ),
      dailyReminderMinutesSinceMidnight: serializer.fromJson<int>(
        json['dailyReminderMinutesSinceMidnight'],
      ),
      budgetWarningEnabled: serializer.fromJson<bool>(
        json['budgetWarningEnabled'],
      ),
      lastBudgetWarningShownAt: serializer.fromJson<DateTime?>(
        json['lastBudgetWarningShownAt'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dailyReminderEnabled': serializer.toJson<bool>(dailyReminderEnabled),
      'dailyReminderMinutesSinceMidnight': serializer.toJson<int>(
        dailyReminderMinutesSinceMidnight,
      ),
      'budgetWarningEnabled': serializer.toJson<bool>(budgetWarningEnabled),
      'lastBudgetWarningShownAt': serializer.toJson<DateTime?>(
        lastBudgetWarningShownAt,
      ),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  NotificationPreferenceRow copyWith({
    int? id,
    bool? dailyReminderEnabled,
    int? dailyReminderMinutesSinceMidnight,
    bool? budgetWarningEnabled,
    Value<DateTime?> lastBudgetWarningShownAt = const Value.absent(),
    DateTime? updatedAt,
  }) => NotificationPreferenceRow(
    id: id ?? this.id,
    dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
    dailyReminderMinutesSinceMidnight:
        dailyReminderMinutesSinceMidnight ??
        this.dailyReminderMinutesSinceMidnight,
    budgetWarningEnabled: budgetWarningEnabled ?? this.budgetWarningEnabled,
    lastBudgetWarningShownAt: lastBudgetWarningShownAt.present
        ? lastBudgetWarningShownAt.value
        : this.lastBudgetWarningShownAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NotificationPreferenceRow copyWithCompanion(
    NotificationPreferenceRowsCompanion data,
  ) {
    return NotificationPreferenceRow(
      id: data.id.present ? data.id.value : this.id,
      dailyReminderEnabled: data.dailyReminderEnabled.present
          ? data.dailyReminderEnabled.value
          : this.dailyReminderEnabled,
      dailyReminderMinutesSinceMidnight:
          data.dailyReminderMinutesSinceMidnight.present
          ? data.dailyReminderMinutesSinceMidnight.value
          : this.dailyReminderMinutesSinceMidnight,
      budgetWarningEnabled: data.budgetWarningEnabled.present
          ? data.budgetWarningEnabled.value
          : this.budgetWarningEnabled,
      lastBudgetWarningShownAt: data.lastBudgetWarningShownAt.present
          ? data.lastBudgetWarningShownAt.value
          : this.lastBudgetWarningShownAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationPreferenceRow(')
          ..write('id: $id, ')
          ..write('dailyReminderEnabled: $dailyReminderEnabled, ')
          ..write(
            'dailyReminderMinutesSinceMidnight: $dailyReminderMinutesSinceMidnight, ',
          )
          ..write('budgetWarningEnabled: $budgetWarningEnabled, ')
          ..write('lastBudgetWarningShownAt: $lastBudgetWarningShownAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dailyReminderEnabled,
    dailyReminderMinutesSinceMidnight,
    budgetWarningEnabled,
    lastBudgetWarningShownAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationPreferenceRow &&
          other.id == this.id &&
          other.dailyReminderEnabled == this.dailyReminderEnabled &&
          other.dailyReminderMinutesSinceMidnight ==
              this.dailyReminderMinutesSinceMidnight &&
          other.budgetWarningEnabled == this.budgetWarningEnabled &&
          other.lastBudgetWarningShownAt == this.lastBudgetWarningShownAt &&
          other.updatedAt == this.updatedAt);
}

class NotificationPreferenceRowsCompanion
    extends UpdateCompanion<NotificationPreferenceRow> {
  final Value<int> id;
  final Value<bool> dailyReminderEnabled;
  final Value<int> dailyReminderMinutesSinceMidnight;
  final Value<bool> budgetWarningEnabled;
  final Value<DateTime?> lastBudgetWarningShownAt;
  final Value<DateTime> updatedAt;
  const NotificationPreferenceRowsCompanion({
    this.id = const Value.absent(),
    this.dailyReminderEnabled = const Value.absent(),
    this.dailyReminderMinutesSinceMidnight = const Value.absent(),
    this.budgetWarningEnabled = const Value.absent(),
    this.lastBudgetWarningShownAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  NotificationPreferenceRowsCompanion.insert({
    this.id = const Value.absent(),
    required bool dailyReminderEnabled,
    required int dailyReminderMinutesSinceMidnight,
    required bool budgetWarningEnabled,
    this.lastBudgetWarningShownAt = const Value.absent(),
    required DateTime updatedAt,
  }) : dailyReminderEnabled = Value(dailyReminderEnabled),
       dailyReminderMinutesSinceMidnight = Value(
         dailyReminderMinutesSinceMidnight,
       ),
       budgetWarningEnabled = Value(budgetWarningEnabled),
       updatedAt = Value(updatedAt);
  static Insertable<NotificationPreferenceRow> custom({
    Expression<int>? id,
    Expression<bool>? dailyReminderEnabled,
    Expression<int>? dailyReminderMinutesSinceMidnight,
    Expression<bool>? budgetWarningEnabled,
    Expression<DateTime>? lastBudgetWarningShownAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dailyReminderEnabled != null)
        'daily_reminder_enabled': dailyReminderEnabled,
      if (dailyReminderMinutesSinceMidnight != null)
        'daily_reminder_minutes_since_midnight':
            dailyReminderMinutesSinceMidnight,
      if (budgetWarningEnabled != null)
        'budget_warning_enabled': budgetWarningEnabled,
      if (lastBudgetWarningShownAt != null)
        'last_budget_warning_shown_at': lastBudgetWarningShownAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  NotificationPreferenceRowsCompanion copyWith({
    Value<int>? id,
    Value<bool>? dailyReminderEnabled,
    Value<int>? dailyReminderMinutesSinceMidnight,
    Value<bool>? budgetWarningEnabled,
    Value<DateTime?>? lastBudgetWarningShownAt,
    Value<DateTime>? updatedAt,
  }) {
    return NotificationPreferenceRowsCompanion(
      id: id ?? this.id,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      dailyReminderMinutesSinceMidnight:
          dailyReminderMinutesSinceMidnight ??
          this.dailyReminderMinutesSinceMidnight,
      budgetWarningEnabled: budgetWarningEnabled ?? this.budgetWarningEnabled,
      lastBudgetWarningShownAt:
          lastBudgetWarningShownAt ?? this.lastBudgetWarningShownAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dailyReminderEnabled.present) {
      map['daily_reminder_enabled'] = Variable<bool>(
        dailyReminderEnabled.value,
      );
    }
    if (dailyReminderMinutesSinceMidnight.present) {
      map['daily_reminder_minutes_since_midnight'] = Variable<int>(
        dailyReminderMinutesSinceMidnight.value,
      );
    }
    if (budgetWarningEnabled.present) {
      map['budget_warning_enabled'] = Variable<bool>(
        budgetWarningEnabled.value,
      );
    }
    if (lastBudgetWarningShownAt.present) {
      map['last_budget_warning_shown_at'] = Variable<DateTime>(
        lastBudgetWarningShownAt.value,
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationPreferenceRowsCompanion(')
          ..write('id: $id, ')
          ..write('dailyReminderEnabled: $dailyReminderEnabled, ')
          ..write(
            'dailyReminderMinutesSinceMidnight: $dailyReminderMinutesSinceMidnight, ',
          )
          ..write('budgetWarningEnabled: $budgetWarningEnabled, ')
          ..write('lastBudgetWarningShownAt: $lastBudgetWarningShownAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $NotificationRecordRowsTable extends NotificationRecordRows
    with TableInfo<$NotificationRecordRowsTable, NotificationRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationRecordRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 32,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _scheduledForMeta = const VerificationMeta(
    'scheduledFor',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledFor = GeneratedColumn<DateTime>(
    'scheduled_for',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliveredAtMeta = const VerificationMeta(
    'deliveredAt',
  );
  @override
  late final GeneratedColumn<DateTime> deliveredAt = GeneratedColumn<DateTime>(
    'delivered_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 32,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    title,
    body,
    payload,
    scheduledFor,
    deliveredAt,
    openedAt,
    status,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    }
    if (data.containsKey('scheduled_for')) {
      context.handle(
        _scheduledForMeta,
        scheduledFor.isAcceptableOrUnknown(
          data['scheduled_for']!,
          _scheduledForMeta,
        ),
      );
    }
    if (data.containsKey('delivered_at')) {
      context.handle(
        _deliveredAtMeta,
        deliveredAt.isAcceptableOrUnknown(
          data['delivered_at']!,
          _deliveredAtMeta,
        ),
      );
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationRecordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      scheduledFor: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_for'],
      ),
      deliveredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}delivered_at'],
      ),
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NotificationRecordRowsTable createAlias(String alias) {
    return $NotificationRecordRowsTable(attachedDatabase, alias);
  }
}

class NotificationRecordRow extends DataClass
    implements Insertable<NotificationRecordRow> {
  final String id;
  final String type;
  final String title;
  final String body;
  final String payload;
  final DateTime? scheduledFor;
  final DateTime? deliveredAt;
  final DateTime? openedAt;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  const NotificationRecordRow({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.payload,
    this.scheduledFor,
    this.deliveredAt,
    this.openedAt,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['payload'] = Variable<String>(payload);
    if (!nullToAbsent || scheduledFor != null) {
      map['scheduled_for'] = Variable<DateTime>(scheduledFor);
    }
    if (!nullToAbsent || deliveredAt != null) {
      map['delivered_at'] = Variable<DateTime>(deliveredAt);
    }
    if (!nullToAbsent || openedAt != null) {
      map['opened_at'] = Variable<DateTime>(openedAt);
    }
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NotificationRecordRowsCompanion toCompanion(bool nullToAbsent) {
    return NotificationRecordRowsCompanion(
      id: Value(id),
      type: Value(type),
      title: Value(title),
      body: Value(body),
      payload: Value(payload),
      scheduledFor: scheduledFor == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledFor),
      deliveredAt: deliveredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveredAt),
      openedAt: openedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(openedAt),
      status: Value(status),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory NotificationRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationRecordRow(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      payload: serializer.fromJson<String>(json['payload']),
      scheduledFor: serializer.fromJson<DateTime?>(json['scheduledFor']),
      deliveredAt: serializer.fromJson<DateTime?>(json['deliveredAt']),
      openedAt: serializer.fromJson<DateTime?>(json['openedAt']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'payload': serializer.toJson<String>(payload),
      'scheduledFor': serializer.toJson<DateTime?>(scheduledFor),
      'deliveredAt': serializer.toJson<DateTime?>(deliveredAt),
      'openedAt': serializer.toJson<DateTime?>(openedAt),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  NotificationRecordRow copyWith({
    String? id,
    String? type,
    String? title,
    String? body,
    String? payload,
    Value<DateTime?> scheduledFor = const Value.absent(),
    Value<DateTime?> deliveredAt = const Value.absent(),
    Value<DateTime?> openedAt = const Value.absent(),
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => NotificationRecordRow(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    body: body ?? this.body,
    payload: payload ?? this.payload,
    scheduledFor: scheduledFor.present ? scheduledFor.value : this.scheduledFor,
    deliveredAt: deliveredAt.present ? deliveredAt.value : this.deliveredAt,
    openedAt: openedAt.present ? openedAt.value : this.openedAt,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NotificationRecordRow copyWithCompanion(
    NotificationRecordRowsCompanion data,
  ) {
    return NotificationRecordRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      payload: data.payload.present ? data.payload.value : this.payload,
      scheduledFor: data.scheduledFor.present
          ? data.scheduledFor.value
          : this.scheduledFor,
      deliveredAt: data.deliveredAt.present
          ? data.deliveredAt.value
          : this.deliveredAt,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationRecordRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('payload: $payload, ')
          ..write('scheduledFor: $scheduledFor, ')
          ..write('deliveredAt: $deliveredAt, ')
          ..write('openedAt: $openedAt, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    title,
    body,
    payload,
    scheduledFor,
    deliveredAt,
    openedAt,
    status,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationRecordRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.title == this.title &&
          other.body == this.body &&
          other.payload == this.payload &&
          other.scheduledFor == this.scheduledFor &&
          other.deliveredAt == this.deliveredAt &&
          other.openedAt == this.openedAt &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class NotificationRecordRowsCompanion
    extends UpdateCompanion<NotificationRecordRow> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> title;
  final Value<String> body;
  final Value<String> payload;
  final Value<DateTime?> scheduledFor;
  final Value<DateTime?> deliveredAt;
  final Value<DateTime?> openedAt;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const NotificationRecordRowsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.payload = const Value.absent(),
    this.scheduledFor = const Value.absent(),
    this.deliveredAt = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationRecordRowsCompanion.insert({
    required String id,
    required String type,
    required String title,
    this.body = const Value.absent(),
    this.payload = const Value.absent(),
    this.scheduledFor = const Value.absent(),
    this.deliveredAt = const Value.absent(),
    this.openedAt = const Value.absent(),
    required String status,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       title = Value(title),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<NotificationRecordRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? payload,
    Expression<DateTime>? scheduledFor,
    Expression<DateTime>? deliveredAt,
    Expression<DateTime>? openedAt,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (payload != null) 'payload': payload,
      if (scheduledFor != null) 'scheduled_for': scheduledFor,
      if (deliveredAt != null) 'delivered_at': deliveredAt,
      if (openedAt != null) 'opened_at': openedAt,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationRecordRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<String>? title,
    Value<String>? body,
    Value<String>? payload,
    Value<DateTime?>? scheduledFor,
    Value<DateTime?>? deliveredAt,
    Value<DateTime?>? openedAt,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return NotificationRecordRowsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      payload: payload ?? this.payload,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      openedAt: openedAt ?? this.openedAt,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (scheduledFor.present) {
      map['scheduled_for'] = Variable<DateTime>(scheduledFor.value);
    }
    if (deliveredAt.present) {
      map['delivered_at'] = Variable<DateTime>(deliveredAt.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationRecordRowsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('payload: $payload, ')
          ..write('scheduledFor: $scheduledFor, ')
          ..write('deliveredAt: $deliveredAt, ')
          ..write('openedAt: $openedAt, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SetupProfilesTable setupProfiles = $SetupProfilesTable(this);
  late final $FixedCommitmentRowsTable fixedCommitmentRows =
      $FixedCommitmentRowsTable(this);
  late final $ExpenseEntryRowsTable expenseEntryRows = $ExpenseEntryRowsTable(
    this,
  );
  late final $ExpenseCategoryRowsTable expenseCategoryRows =
      $ExpenseCategoryRowsTable(this);
  late final $SavingsGoalRowsTable savingsGoalRows = $SavingsGoalRowsTable(
    this,
  );
  late final $NotificationPreferenceRowsTable notificationPreferenceRows =
      $NotificationPreferenceRowsTable(this);
  late final $NotificationRecordRowsTable notificationRecordRows =
      $NotificationRecordRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    setupProfiles,
    fixedCommitmentRows,
    expenseEntryRows,
    expenseCategoryRows,
    savingsGoalRows,
    notificationPreferenceRows,
    notificationRecordRows,
  ];
}

typedef $$SetupProfilesTableCreateCompanionBuilder =
    SetupProfilesCompanion Function({
      Value<int> id,
      required double monthlyIncome,
      required int salaryCycleStartDay,
      Value<String> salaryCycleType,
      Value<DateTime?> salaryCycleAnchorDate,
      required double savingsGoalTargetAmount,
      required double monthlyPlannedSaving,
      required bool reminderEnabled,
      required int reminderMinutesSinceMidnight,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$SetupProfilesTableUpdateCompanionBuilder =
    SetupProfilesCompanion Function({
      Value<int> id,
      Value<double> monthlyIncome,
      Value<int> salaryCycleStartDay,
      Value<String> salaryCycleType,
      Value<DateTime?> salaryCycleAnchorDate,
      Value<double> savingsGoalTargetAmount,
      Value<double> monthlyPlannedSaving,
      Value<bool> reminderEnabled,
      Value<int> reminderMinutesSinceMidnight,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$SetupProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $SetupProfilesTable> {
  $$SetupProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get monthlyIncome => $composableBuilder(
    column: $table.monthlyIncome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get salaryCycleStartDay => $composableBuilder(
    column: $table.salaryCycleStartDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get salaryCycleType => $composableBuilder(
    column: $table.salaryCycleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get salaryCycleAnchorDate => $composableBuilder(
    column: $table.salaryCycleAnchorDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get savingsGoalTargetAmount => $composableBuilder(
    column: $table.savingsGoalTargetAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get monthlyPlannedSaving => $composableBuilder(
    column: $table.monthlyPlannedSaving,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinutesSinceMidnight => $composableBuilder(
    column: $table.reminderMinutesSinceMidnight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SetupProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $SetupProfilesTable> {
  $$SetupProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get monthlyIncome => $composableBuilder(
    column: $table.monthlyIncome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salaryCycleStartDay => $composableBuilder(
    column: $table.salaryCycleStartDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get salaryCycleType => $composableBuilder(
    column: $table.salaryCycleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get salaryCycleAnchorDate => $composableBuilder(
    column: $table.salaryCycleAnchorDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get savingsGoalTargetAmount => $composableBuilder(
    column: $table.savingsGoalTargetAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get monthlyPlannedSaving => $composableBuilder(
    column: $table.monthlyPlannedSaving,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinutesSinceMidnight => $composableBuilder(
    column: $table.reminderMinutesSinceMidnight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SetupProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SetupProfilesTable> {
  $$SetupProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get monthlyIncome => $composableBuilder(
    column: $table.monthlyIncome,
    builder: (column) => column,
  );

  GeneratedColumn<int> get salaryCycleStartDay => $composableBuilder(
    column: $table.salaryCycleStartDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get salaryCycleType => $composableBuilder(
    column: $table.salaryCycleType,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get salaryCycleAnchorDate => $composableBuilder(
    column: $table.salaryCycleAnchorDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get savingsGoalTargetAmount => $composableBuilder(
    column: $table.savingsGoalTargetAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get monthlyPlannedSaving => $composableBuilder(
    column: $table.monthlyPlannedSaving,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinutesSinceMidnight => $composableBuilder(
    column: $table.reminderMinutesSinceMidnight,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SetupProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SetupProfilesTable,
          SetupProfileRow,
          $$SetupProfilesTableFilterComposer,
          $$SetupProfilesTableOrderingComposer,
          $$SetupProfilesTableAnnotationComposer,
          $$SetupProfilesTableCreateCompanionBuilder,
          $$SetupProfilesTableUpdateCompanionBuilder,
          (
            SetupProfileRow,
            BaseReferences<_$AppDatabase, $SetupProfilesTable, SetupProfileRow>,
          ),
          SetupProfileRow,
          PrefetchHooks Function()
        > {
  $$SetupProfilesTableTableManager(_$AppDatabase db, $SetupProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SetupProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SetupProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SetupProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> monthlyIncome = const Value.absent(),
                Value<int> salaryCycleStartDay = const Value.absent(),
                Value<String> salaryCycleType = const Value.absent(),
                Value<DateTime?> salaryCycleAnchorDate = const Value.absent(),
                Value<double> savingsGoalTargetAmount = const Value.absent(),
                Value<double> monthlyPlannedSaving = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> reminderMinutesSinceMidnight = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SetupProfilesCompanion(
                id: id,
                monthlyIncome: monthlyIncome,
                salaryCycleStartDay: salaryCycleStartDay,
                salaryCycleType: salaryCycleType,
                salaryCycleAnchorDate: salaryCycleAnchorDate,
                savingsGoalTargetAmount: savingsGoalTargetAmount,
                monthlyPlannedSaving: monthlyPlannedSaving,
                reminderEnabled: reminderEnabled,
                reminderMinutesSinceMidnight: reminderMinutesSinceMidnight,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required double monthlyIncome,
                required int salaryCycleStartDay,
                Value<String> salaryCycleType = const Value.absent(),
                Value<DateTime?> salaryCycleAnchorDate = const Value.absent(),
                required double savingsGoalTargetAmount,
                required double monthlyPlannedSaving,
                required bool reminderEnabled,
                required int reminderMinutesSinceMidnight,
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => SetupProfilesCompanion.insert(
                id: id,
                monthlyIncome: monthlyIncome,
                salaryCycleStartDay: salaryCycleStartDay,
                salaryCycleType: salaryCycleType,
                salaryCycleAnchorDate: salaryCycleAnchorDate,
                savingsGoalTargetAmount: savingsGoalTargetAmount,
                monthlyPlannedSaving: monthlyPlannedSaving,
                reminderEnabled: reminderEnabled,
                reminderMinutesSinceMidnight: reminderMinutesSinceMidnight,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SetupProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SetupProfilesTable,
      SetupProfileRow,
      $$SetupProfilesTableFilterComposer,
      $$SetupProfilesTableOrderingComposer,
      $$SetupProfilesTableAnnotationComposer,
      $$SetupProfilesTableCreateCompanionBuilder,
      $$SetupProfilesTableUpdateCompanionBuilder,
      (
        SetupProfileRow,
        BaseReferences<_$AppDatabase, $SetupProfilesTable, SetupProfileRow>,
      ),
      SetupProfileRow,
      PrefetchHooks Function()
    >;
typedef $$FixedCommitmentRowsTableCreateCompanionBuilder =
    FixedCommitmentRowsCompanion Function({
      Value<int> id,
      required String name,
      required double amount,
    });
typedef $$FixedCommitmentRowsTableUpdateCompanionBuilder =
    FixedCommitmentRowsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<double> amount,
    });

class $$FixedCommitmentRowsTableFilterComposer
    extends Composer<_$AppDatabase, $FixedCommitmentRowsTable> {
  $$FixedCommitmentRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FixedCommitmentRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $FixedCommitmentRowsTable> {
  $$FixedCommitmentRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FixedCommitmentRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FixedCommitmentRowsTable> {
  $$FixedCommitmentRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);
}

class $$FixedCommitmentRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FixedCommitmentRowsTable,
          FixedCommitmentRow,
          $$FixedCommitmentRowsTableFilterComposer,
          $$FixedCommitmentRowsTableOrderingComposer,
          $$FixedCommitmentRowsTableAnnotationComposer,
          $$FixedCommitmentRowsTableCreateCompanionBuilder,
          $$FixedCommitmentRowsTableUpdateCompanionBuilder,
          (
            FixedCommitmentRow,
            BaseReferences<
              _$AppDatabase,
              $FixedCommitmentRowsTable,
              FixedCommitmentRow
            >,
          ),
          FixedCommitmentRow,
          PrefetchHooks Function()
        > {
  $$FixedCommitmentRowsTableTableManager(
    _$AppDatabase db,
    $FixedCommitmentRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FixedCommitmentRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FixedCommitmentRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FixedCommitmentRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> amount = const Value.absent(),
              }) => FixedCommitmentRowsCompanion(
                id: id,
                name: name,
                amount: amount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required double amount,
              }) => FixedCommitmentRowsCompanion.insert(
                id: id,
                name: name,
                amount: amount,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FixedCommitmentRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FixedCommitmentRowsTable,
      FixedCommitmentRow,
      $$FixedCommitmentRowsTableFilterComposer,
      $$FixedCommitmentRowsTableOrderingComposer,
      $$FixedCommitmentRowsTableAnnotationComposer,
      $$FixedCommitmentRowsTableCreateCompanionBuilder,
      $$FixedCommitmentRowsTableUpdateCompanionBuilder,
      (
        FixedCommitmentRow,
        BaseReferences<
          _$AppDatabase,
          $FixedCommitmentRowsTable,
          FixedCommitmentRow
        >,
      ),
      FixedCommitmentRow,
      PrefetchHooks Function()
    >;
typedef $$ExpenseEntryRowsTableCreateCompanionBuilder =
    ExpenseEntryRowsCompanion Function({
      Value<int> id,
      required double amount,
      required String category,
      Value<String> description,
      required DateTime spentAt,
      required String source,
      Value<String> transcript,
      required DateTime createdAt,
    });
typedef $$ExpenseEntryRowsTableUpdateCompanionBuilder =
    ExpenseEntryRowsCompanion Function({
      Value<int> id,
      Value<double> amount,
      Value<String> category,
      Value<String> description,
      Value<DateTime> spentAt,
      Value<String> source,
      Value<String> transcript,
      Value<DateTime> createdAt,
    });

class $$ExpenseEntryRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenseEntryRowsTable> {
  $$ExpenseEntryRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpenseEntryRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenseEntryRowsTable> {
  $$ExpenseEntryRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpenseEntryRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenseEntryRowsTable> {
  $$ExpenseEntryRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get spentAt =>
      $composableBuilder(column: $table.spentAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ExpenseEntryRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpenseEntryRowsTable,
          ExpenseEntryRow,
          $$ExpenseEntryRowsTableFilterComposer,
          $$ExpenseEntryRowsTableOrderingComposer,
          $$ExpenseEntryRowsTableAnnotationComposer,
          $$ExpenseEntryRowsTableCreateCompanionBuilder,
          $$ExpenseEntryRowsTableUpdateCompanionBuilder,
          (
            ExpenseEntryRow,
            BaseReferences<
              _$AppDatabase,
              $ExpenseEntryRowsTable,
              ExpenseEntryRow
            >,
          ),
          ExpenseEntryRow,
          PrefetchHooks Function()
        > {
  $$ExpenseEntryRowsTableTableManager(
    _$AppDatabase db,
    $ExpenseEntryRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseEntryRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseEntryRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseEntryRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<DateTime> spentAt = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> transcript = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ExpenseEntryRowsCompanion(
                id: id,
                amount: amount,
                category: category,
                description: description,
                spentAt: spentAt,
                source: source,
                transcript: transcript,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required double amount,
                required String category,
                Value<String> description = const Value.absent(),
                required DateTime spentAt,
                required String source,
                Value<String> transcript = const Value.absent(),
                required DateTime createdAt,
              }) => ExpenseEntryRowsCompanion.insert(
                id: id,
                amount: amount,
                category: category,
                description: description,
                spentAt: spentAt,
                source: source,
                transcript: transcript,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpenseEntryRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpenseEntryRowsTable,
      ExpenseEntryRow,
      $$ExpenseEntryRowsTableFilterComposer,
      $$ExpenseEntryRowsTableOrderingComposer,
      $$ExpenseEntryRowsTableAnnotationComposer,
      $$ExpenseEntryRowsTableCreateCompanionBuilder,
      $$ExpenseEntryRowsTableUpdateCompanionBuilder,
      (
        ExpenseEntryRow,
        BaseReferences<_$AppDatabase, $ExpenseEntryRowsTable, ExpenseEntryRow>,
      ),
      ExpenseEntryRow,
      PrefetchHooks Function()
    >;
typedef $$ExpenseCategoryRowsTableCreateCompanionBuilder =
    ExpenseCategoryRowsCompanion Function({
      required String id,
      required String name,
      required bool isDefault,
      required bool isEnabled,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ExpenseCategoryRowsTableUpdateCompanionBuilder =
    ExpenseCategoryRowsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<bool> isDefault,
      Value<bool> isEnabled,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ExpenseCategoryRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenseCategoryRowsTable> {
  $$ExpenseCategoryRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpenseCategoryRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenseCategoryRowsTable> {
  $$ExpenseCategoryRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpenseCategoryRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenseCategoryRowsTable> {
  $$ExpenseCategoryRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ExpenseCategoryRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpenseCategoryRowsTable,
          ExpenseCategoryRow,
          $$ExpenseCategoryRowsTableFilterComposer,
          $$ExpenseCategoryRowsTableOrderingComposer,
          $$ExpenseCategoryRowsTableAnnotationComposer,
          $$ExpenseCategoryRowsTableCreateCompanionBuilder,
          $$ExpenseCategoryRowsTableUpdateCompanionBuilder,
          (
            ExpenseCategoryRow,
            BaseReferences<
              _$AppDatabase,
              $ExpenseCategoryRowsTable,
              ExpenseCategoryRow
            >,
          ),
          ExpenseCategoryRow,
          PrefetchHooks Function()
        > {
  $$ExpenseCategoryRowsTableTableManager(
    _$AppDatabase db,
    $ExpenseCategoryRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseCategoryRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseCategoryRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ExpenseCategoryRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpenseCategoryRowsCompanion(
                id: id,
                name: name,
                isDefault: isDefault,
                isEnabled: isEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required bool isDefault,
                required bool isEnabled,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ExpenseCategoryRowsCompanion.insert(
                id: id,
                name: name,
                isDefault: isDefault,
                isEnabled: isEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpenseCategoryRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpenseCategoryRowsTable,
      ExpenseCategoryRow,
      $$ExpenseCategoryRowsTableFilterComposer,
      $$ExpenseCategoryRowsTableOrderingComposer,
      $$ExpenseCategoryRowsTableAnnotationComposer,
      $$ExpenseCategoryRowsTableCreateCompanionBuilder,
      $$ExpenseCategoryRowsTableUpdateCompanionBuilder,
      (
        ExpenseCategoryRow,
        BaseReferences<
          _$AppDatabase,
          $ExpenseCategoryRowsTable,
          ExpenseCategoryRow
        >,
      ),
      ExpenseCategoryRow,
      PrefetchHooks Function()
    >;
typedef $$SavingsGoalRowsTableCreateCompanionBuilder =
    SavingsGoalRowsCompanion Function({
      Value<int> id,
      required double targetAmount,
      required double currentSavedAmount,
      required double monthlyPlannedSaving,
      required DateTime startDate,
      Value<DateTime?> targetDate,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$SavingsGoalRowsTableUpdateCompanionBuilder =
    SavingsGoalRowsCompanion Function({
      Value<int> id,
      Value<double> targetAmount,
      Value<double> currentSavedAmount,
      Value<double> monthlyPlannedSaving,
      Value<DateTime> startDate,
      Value<DateTime?> targetDate,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$SavingsGoalRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SavingsGoalRowsTable> {
  $$SavingsGoalRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get currentSavedAmount => $composableBuilder(
    column: $table.currentSavedAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get monthlyPlannedSaving => $composableBuilder(
    column: $table.monthlyPlannedSaving,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavingsGoalRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavingsGoalRowsTable> {
  $$SavingsGoalRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get currentSavedAmount => $composableBuilder(
    column: $table.currentSavedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get monthlyPlannedSaving => $composableBuilder(
    column: $table.monthlyPlannedSaving,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavingsGoalRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavingsGoalRowsTable> {
  $$SavingsGoalRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get currentSavedAmount => $composableBuilder(
    column: $table.currentSavedAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get monthlyPlannedSaving => $composableBuilder(
    column: $table.monthlyPlannedSaving,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SavingsGoalRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavingsGoalRowsTable,
          SavingsGoalRow,
          $$SavingsGoalRowsTableFilterComposer,
          $$SavingsGoalRowsTableOrderingComposer,
          $$SavingsGoalRowsTableAnnotationComposer,
          $$SavingsGoalRowsTableCreateCompanionBuilder,
          $$SavingsGoalRowsTableUpdateCompanionBuilder,
          (
            SavingsGoalRow,
            BaseReferences<
              _$AppDatabase,
              $SavingsGoalRowsTable,
              SavingsGoalRow
            >,
          ),
          SavingsGoalRow,
          PrefetchHooks Function()
        > {
  $$SavingsGoalRowsTableTableManager(
    _$AppDatabase db,
    $SavingsGoalRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavingsGoalRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavingsGoalRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavingsGoalRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> targetAmount = const Value.absent(),
                Value<double> currentSavedAmount = const Value.absent(),
                Value<double> monthlyPlannedSaving = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime?> targetDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SavingsGoalRowsCompanion(
                id: id,
                targetAmount: targetAmount,
                currentSavedAmount: currentSavedAmount,
                monthlyPlannedSaving: monthlyPlannedSaving,
                startDate: startDate,
                targetDate: targetDate,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required double targetAmount,
                required double currentSavedAmount,
                required double monthlyPlannedSaving,
                required DateTime startDate,
                Value<DateTime?> targetDate = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => SavingsGoalRowsCompanion.insert(
                id: id,
                targetAmount: targetAmount,
                currentSavedAmount: currentSavedAmount,
                monthlyPlannedSaving: monthlyPlannedSaving,
                startDate: startDate,
                targetDate: targetDate,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavingsGoalRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavingsGoalRowsTable,
      SavingsGoalRow,
      $$SavingsGoalRowsTableFilterComposer,
      $$SavingsGoalRowsTableOrderingComposer,
      $$SavingsGoalRowsTableAnnotationComposer,
      $$SavingsGoalRowsTableCreateCompanionBuilder,
      $$SavingsGoalRowsTableUpdateCompanionBuilder,
      (
        SavingsGoalRow,
        BaseReferences<_$AppDatabase, $SavingsGoalRowsTable, SavingsGoalRow>,
      ),
      SavingsGoalRow,
      PrefetchHooks Function()
    >;
typedef $$NotificationPreferenceRowsTableCreateCompanionBuilder =
    NotificationPreferenceRowsCompanion Function({
      Value<int> id,
      required bool dailyReminderEnabled,
      required int dailyReminderMinutesSinceMidnight,
      required bool budgetWarningEnabled,
      Value<DateTime?> lastBudgetWarningShownAt,
      required DateTime updatedAt,
    });
typedef $$NotificationPreferenceRowsTableUpdateCompanionBuilder =
    NotificationPreferenceRowsCompanion Function({
      Value<int> id,
      Value<bool> dailyReminderEnabled,
      Value<int> dailyReminderMinutesSinceMidnight,
      Value<bool> budgetWarningEnabled,
      Value<DateTime?> lastBudgetWarningShownAt,
      Value<DateTime> updatedAt,
    });

class $$NotificationPreferenceRowsTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationPreferenceRowsTable> {
  $$NotificationPreferenceRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dailyReminderEnabled => $composableBuilder(
    column: $table.dailyReminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyReminderMinutesSinceMidnight =>
      $composableBuilder(
        column: $table.dailyReminderMinutesSinceMidnight,
        builder: (column) => ColumnFilters(column),
      );

  ColumnFilters<bool> get budgetWarningEnabled => $composableBuilder(
    column: $table.budgetWarningEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastBudgetWarningShownAt => $composableBuilder(
    column: $table.lastBudgetWarningShownAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotificationPreferenceRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationPreferenceRowsTable> {
  $$NotificationPreferenceRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dailyReminderEnabled => $composableBuilder(
    column: $table.dailyReminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyReminderMinutesSinceMidnight =>
      $composableBuilder(
        column: $table.dailyReminderMinutesSinceMidnight,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<bool> get budgetWarningEnabled => $composableBuilder(
    column: $table.budgetWarningEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastBudgetWarningShownAt => $composableBuilder(
    column: $table.lastBudgetWarningShownAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotificationPreferenceRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationPreferenceRowsTable> {
  $$NotificationPreferenceRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get dailyReminderEnabled => $composableBuilder(
    column: $table.dailyReminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyReminderMinutesSinceMidnight =>
      $composableBuilder(
        column: $table.dailyReminderMinutesSinceMidnight,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get budgetWarningEnabled => $composableBuilder(
    column: $table.budgetWarningEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastBudgetWarningShownAt => $composableBuilder(
    column: $table.lastBudgetWarningShownAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$NotificationPreferenceRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationPreferenceRowsTable,
          NotificationPreferenceRow,
          $$NotificationPreferenceRowsTableFilterComposer,
          $$NotificationPreferenceRowsTableOrderingComposer,
          $$NotificationPreferenceRowsTableAnnotationComposer,
          $$NotificationPreferenceRowsTableCreateCompanionBuilder,
          $$NotificationPreferenceRowsTableUpdateCompanionBuilder,
          (
            NotificationPreferenceRow,
            BaseReferences<
              _$AppDatabase,
              $NotificationPreferenceRowsTable,
              NotificationPreferenceRow
            >,
          ),
          NotificationPreferenceRow,
          PrefetchHooks Function()
        > {
  $$NotificationPreferenceRowsTableTableManager(
    _$AppDatabase db,
    $NotificationPreferenceRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationPreferenceRowsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$NotificationPreferenceRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$NotificationPreferenceRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> dailyReminderEnabled = const Value.absent(),
                Value<int> dailyReminderMinutesSinceMidnight =
                    const Value.absent(),
                Value<bool> budgetWarningEnabled = const Value.absent(),
                Value<DateTime?> lastBudgetWarningShownAt =
                    const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => NotificationPreferenceRowsCompanion(
                id: id,
                dailyReminderEnabled: dailyReminderEnabled,
                dailyReminderMinutesSinceMidnight:
                    dailyReminderMinutesSinceMidnight,
                budgetWarningEnabled: budgetWarningEnabled,
                lastBudgetWarningShownAt: lastBudgetWarningShownAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required bool dailyReminderEnabled,
                required int dailyReminderMinutesSinceMidnight,
                required bool budgetWarningEnabled,
                Value<DateTime?> lastBudgetWarningShownAt =
                    const Value.absent(),
                required DateTime updatedAt,
              }) => NotificationPreferenceRowsCompanion.insert(
                id: id,
                dailyReminderEnabled: dailyReminderEnabled,
                dailyReminderMinutesSinceMidnight:
                    dailyReminderMinutesSinceMidnight,
                budgetWarningEnabled: budgetWarningEnabled,
                lastBudgetWarningShownAt: lastBudgetWarningShownAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotificationPreferenceRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationPreferenceRowsTable,
      NotificationPreferenceRow,
      $$NotificationPreferenceRowsTableFilterComposer,
      $$NotificationPreferenceRowsTableOrderingComposer,
      $$NotificationPreferenceRowsTableAnnotationComposer,
      $$NotificationPreferenceRowsTableCreateCompanionBuilder,
      $$NotificationPreferenceRowsTableUpdateCompanionBuilder,
      (
        NotificationPreferenceRow,
        BaseReferences<
          _$AppDatabase,
          $NotificationPreferenceRowsTable,
          NotificationPreferenceRow
        >,
      ),
      NotificationPreferenceRow,
      PrefetchHooks Function()
    >;
typedef $$NotificationRecordRowsTableCreateCompanionBuilder =
    NotificationRecordRowsCompanion Function({
      required String id,
      required String type,
      required String title,
      Value<String> body,
      Value<String> payload,
      Value<DateTime?> scheduledFor,
      Value<DateTime?> deliveredAt,
      Value<DateTime?> openedAt,
      required String status,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$NotificationRecordRowsTableUpdateCompanionBuilder =
    NotificationRecordRowsCompanion Function({
      Value<String> id,
      Value<String> type,
      Value<String> title,
      Value<String> body,
      Value<String> payload,
      Value<DateTime?> scheduledFor,
      Value<DateTime?> deliveredAt,
      Value<DateTime?> openedAt,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$NotificationRecordRowsTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationRecordRowsTable> {
  $$NotificationRecordRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotificationRecordRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationRecordRowsTable> {
  $$NotificationRecordRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotificationRecordRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationRecordRowsTable> {
  $$NotificationRecordRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$NotificationRecordRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationRecordRowsTable,
          NotificationRecordRow,
          $$NotificationRecordRowsTableFilterComposer,
          $$NotificationRecordRowsTableOrderingComposer,
          $$NotificationRecordRowsTableAnnotationComposer,
          $$NotificationRecordRowsTableCreateCompanionBuilder,
          $$NotificationRecordRowsTableUpdateCompanionBuilder,
          (
            NotificationRecordRow,
            BaseReferences<
              _$AppDatabase,
              $NotificationRecordRowsTable,
              NotificationRecordRow
            >,
          ),
          NotificationRecordRow,
          PrefetchHooks Function()
        > {
  $$NotificationRecordRowsTableTableManager(
    _$AppDatabase db,
    $NotificationRecordRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationRecordRowsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$NotificationRecordRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$NotificationRecordRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime?> scheduledFor = const Value.absent(),
                Value<DateTime?> deliveredAt = const Value.absent(),
                Value<DateTime?> openedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationRecordRowsCompanion(
                id: id,
                type: type,
                title: title,
                body: body,
                payload: payload,
                scheduledFor: scheduledFor,
                deliveredAt: deliveredAt,
                openedAt: openedAt,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                required String title,
                Value<String> body = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime?> scheduledFor = const Value.absent(),
                Value<DateTime?> deliveredAt = const Value.absent(),
                Value<DateTime?> openedAt = const Value.absent(),
                required String status,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => NotificationRecordRowsCompanion.insert(
                id: id,
                type: type,
                title: title,
                body: body,
                payload: payload,
                scheduledFor: scheduledFor,
                deliveredAt: deliveredAt,
                openedAt: openedAt,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotificationRecordRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationRecordRowsTable,
      NotificationRecordRow,
      $$NotificationRecordRowsTableFilterComposer,
      $$NotificationRecordRowsTableOrderingComposer,
      $$NotificationRecordRowsTableAnnotationComposer,
      $$NotificationRecordRowsTableCreateCompanionBuilder,
      $$NotificationRecordRowsTableUpdateCompanionBuilder,
      (
        NotificationRecordRow,
        BaseReferences<
          _$AppDatabase,
          $NotificationRecordRowsTable,
          NotificationRecordRow
        >,
      ),
      NotificationRecordRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SetupProfilesTableTableManager get setupProfiles =>
      $$SetupProfilesTableTableManager(_db, _db.setupProfiles);
  $$FixedCommitmentRowsTableTableManager get fixedCommitmentRows =>
      $$FixedCommitmentRowsTableTableManager(_db, _db.fixedCommitmentRows);
  $$ExpenseEntryRowsTableTableManager get expenseEntryRows =>
      $$ExpenseEntryRowsTableTableManager(_db, _db.expenseEntryRows);
  $$ExpenseCategoryRowsTableTableManager get expenseCategoryRows =>
      $$ExpenseCategoryRowsTableTableManager(_db, _db.expenseCategoryRows);
  $$SavingsGoalRowsTableTableManager get savingsGoalRows =>
      $$SavingsGoalRowsTableTableManager(_db, _db.savingsGoalRows);
  $$NotificationPreferenceRowsTableTableManager
  get notificationPreferenceRows =>
      $$NotificationPreferenceRowsTableTableManager(
        _db,
        _db.notificationPreferenceRows,
      );
  $$NotificationRecordRowsTableTableManager get notificationRecordRows =>
      $$NotificationRecordRowsTableTableManager(
        _db,
        _db.notificationRecordRows,
      );
}
