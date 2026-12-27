class UserBadge {
  static const imagePath = 'assets/images/badge.png';

  final String quizId;
  // The attempt that earned it, never changes.
  // null = the quiz was passed before the app kept attempts.
  final String? attemptId;
  final DateTime earnedAt;

  const UserBadge({
    required this.quizId,
    required this.attemptId,
    required this.earnedAt,
  });
}
