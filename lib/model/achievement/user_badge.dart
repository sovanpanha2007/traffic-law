class UserBadge {
  static const imagePath = 'assets/images/badge.png';

  final String quizId;
  final String attemptId; // the attempt that earned it, never changes
  final DateTime earnedAt;

  const UserBadge({
    required this.quizId,
    required this.attemptId,
    required this.earnedAt,
  });
}
