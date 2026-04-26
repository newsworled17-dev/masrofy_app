import '../../insights/domain/insights_models.dart';
import 'notification_preferences.dart';

class BudgetWarningMessage {
  const BudgetWarningMessage({required this.title, required this.body});

  final String title;
  final String body;
}

class NotificationRulesEngine {
  const NotificationRulesEngine();

  BudgetWarningMessage? budgetWarningFor({
    required InsightsSnapshot? snapshot,
    required NotificationPreferences preferences,
    required DateTime now,
  }) {
    if (!preferences.budgetWarningEnabled || snapshot == null) {
      return null;
    }

    if (_isSameDay(preferences.lastBudgetWarningShownAt, now)) {
      return null;
    }

    final warning = snapshot.allInsights.where(_isBudgetWarning).firstOrNull;
    if (warning == null) {
      return null;
    }

    return BudgetWarningMessage(
      title: warning.title,
      body: warning.action.isEmpty ? warning.reason : warning.action,
    );
  }

  bool _isBudgetWarning(InsightItem insight) {
    return insight.type == InsightType.warning && insight.importance >= 80;
  }

  bool _isSameDay(DateTime? value, DateTime now) {
    return value != null &&
        value.year == now.year &&
        value.month == now.month &&
        value.day == now.day;
  }
}
