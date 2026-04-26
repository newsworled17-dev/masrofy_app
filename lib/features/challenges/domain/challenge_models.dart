enum ChallengeType {
  sevenDayCommitment,
  saveAmountThisWeek,
  reduceTopCategory,
}

enum ChallengeStatus { active, completed, locked }

class ChallengeSnapshot {
  const ChallengeSnapshot({
    required this.type,
    required this.title,
    required this.progressLabel,
    required this.message,
    required this.status,
    required this.progressRatio,
    this.currentValue = 0,
    this.targetValue = 0,
    this.categoryName,
  });

  final ChallengeType type;
  final String title;
  final String progressLabel;
  final String message;
  final ChallengeStatus status;
  final double progressRatio;
  final double currentValue;
  final double targetValue;
  final String? categoryName;

  bool get isLocked => status == ChallengeStatus.locked;

  bool get isCompleted => status == ChallengeStatus.completed;
}

class ChallengesSnapshot {
  const ChallengesSnapshot({
    required this.challenges,
    required this.currentChallenge,
  });

  final List<ChallengeSnapshot> challenges;
  final ChallengeSnapshot currentChallenge;
}
