import 'dart:async';

import 'package:masrofy_app/features/onboarding/domain/setup_profile.dart';
import 'package:masrofy_app/features/onboarding/domain/setup_repository.dart';

class FakeSetupRepository implements SetupRepository {
  FakeSetupRepository([this.profile]);

  SetupProfile? profile;
  final _controller = StreamController<SetupProfile?>.broadcast();

  @override
  Stream<SetupProfile?> watchProfile() async* {
    yield profile;
    yield* _controller.stream;
  }

  @override
  Future<SetupProfile?> loadProfile() async => profile;

  @override
  Future<void> saveProfile(SetupProfile profile) async {
    this.profile = profile;
    _controller.add(profile);
  }

  @override
  Future<bool> hasCompletedSetup() async => profile != null;

  Future<void> close() => _controller.close();
}

SetupProfile testSetupProfile({
  double monthlyIncome = 15000,
  int salaryCycleStartDay = 1,
  List<FixedCommitment>? commitments,
  double savingsGoalTargetAmount = 12000,
  double monthlyPlannedSaving = 3200,
}) {
  return SetupProfile(
    monthlyIncome: monthlyIncome,
    salaryCycleStartDay: salaryCycleStartDay,
    commitments:
        commitments ??
        const [
          FixedCommitment(name: 'إيجار', amount: 3000),
          FixedCommitment(name: 'اشتراكات', amount: 2200),
        ],
    savingsGoalTargetAmount: savingsGoalTargetAmount,
    monthlyPlannedSaving: monthlyPlannedSaving,
    reminder: const ReminderPreference(
      enabled: true,
      minutesSinceMidnight: 20 * 60,
    ),
  );
}
