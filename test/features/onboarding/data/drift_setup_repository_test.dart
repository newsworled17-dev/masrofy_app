import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:masrofy_app/core/data/local/app_database.dart';
import 'package:masrofy_app/features/onboarding/data/drift_setup_repository.dart';

import '../../../helpers/fake_setup_repository.dart';

void main() {
  late AppDatabase database;
  late DriftSetupRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftSetupRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('saves and loads a setup profile', () async {
    final profile = testSetupProfile();

    await repository.saveProfile(profile);
    final saved = await repository.loadProfile();

    expect(saved, isNotNull);
    expect(saved!.monthlyIncome, 15000);
    expect(saved.fixedCommitmentsTotal, 5200);
    expect(saved.savingsGoalTargetAmount, 12000);
    expect(saved.reminder.minutesSinceMidnight, 20 * 60);
  });

  test('reports completion after setup is saved', () async {
    expect(await repository.hasCompletedSetup(), isFalse);

    await repository.saveProfile(testSetupProfile());

    expect(await repository.hasCompletedSetup(), isTrue);
  });

  test('watchProfile emits saved changes', () async {
    final emissions = <double?>[];
    final subscription = repository
        .watchProfile()
        .map((profile) => profile?.monthlyIncome)
        .listen(emissions.add);

    await repository.saveProfile(testSetupProfile(monthlyIncome: 18000));
    await Future<void>.delayed(Duration.zero);

    expect(emissions, contains(18000));
    await subscription.cancel();
  });
}
