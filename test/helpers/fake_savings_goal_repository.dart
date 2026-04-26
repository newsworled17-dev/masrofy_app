import 'dart:async';

import 'package:masrofy_app/features/savings/domain/savings_goal.dart';
import 'package:masrofy_app/features/savings/domain/savings_goal_repository.dart';

class FakeSavingsGoalRepository implements SavingsGoalRepository {
  FakeSavingsGoalRepository([this.goal]);

  SavingsGoal? goal;
  final _controller = StreamController<SavingsGoal?>.broadcast();

  @override
  Stream<SavingsGoal?> watchGoal() async* {
    yield goal;
    yield* _controller.stream;
  }

  @override
  Future<SavingsGoal?> loadGoal() async => goal;

  @override
  Future<void> saveGoal(SavingsGoal goal) async {
    this.goal = goal;
    _controller.add(goal);
  }

  Future<void> close() => _controller.close();
}

SavingsGoal testSavingsGoal({
  double targetAmount = 12000,
  double currentSavedAmount = 3000,
  double monthlyPlannedSaving = 3200,
  DateTime? startDate,
  DateTime? targetDate,
}) {
  return SavingsGoal(
    targetAmount: targetAmount,
    currentSavedAmount: currentSavedAmount,
    monthlyPlannedSaving: monthlyPlannedSaving,
    startDate: startDate ?? DateTime(2026, 4, 1),
    targetDate: targetDate,
  );
}
