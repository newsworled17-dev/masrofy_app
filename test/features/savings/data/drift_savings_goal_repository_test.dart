import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy_app/core/data/local/app_database.dart';
import 'package:masrofy_app/features/savings/data/drift_savings_goal_repository.dart';

import '../../../helpers/fake_savings_goal_repository.dart';

void main() {
  late AppDatabase database;
  late DriftSavingsGoalRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftSavingsGoalRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('saves and loads the active savings goal', () async {
    await repository.saveGoal(testSavingsGoal());

    final saved = await repository.loadGoal();

    expect(saved, isNotNull);
    expect(saved!.targetAmount, 12000);
    expect(saved.currentSavedAmount, 3000);
    expect(saved.monthlyPlannedSaving, 3200);
  });

  test('watchGoal emits saved changes', () async {
    final emissions = <double?>[];
    final subscription = repository
        .watchGoal()
        .map((goal) => goal?.targetAmount)
        .listen(emissions.add);

    await repository.saveGoal(testSavingsGoal(targetAmount: 18000));
    await Future<void>.delayed(Duration.zero);

    expect(emissions, contains(18000));
    await subscription.cancel();
  });
}
