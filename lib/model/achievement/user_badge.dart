class UserBadge {
  static const imagePath = 'assets/images/badge.png';

  final String quizId;
  final DateTime earnedAt;

  const UserBadge({required this.quizId, required this.earnedAt});
}
