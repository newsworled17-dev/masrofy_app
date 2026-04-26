import 'savings_goal.dart';

abstract interface class SavingsGoalRepository {
  Stream<SavingsGoal?> watchGoal();
  Future<SavingsGoal?> loadGoal();
  Future<void> saveGoal(SavingsGoal goal);
}
