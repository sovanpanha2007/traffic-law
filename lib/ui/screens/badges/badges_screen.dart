import 'package:flutter/material.dart';

import '../../../model/achievement/certificate.dart';
import '../../../model/achievement/user_badge.dart';
import '../../../model/learning/learning_point.dart';
import '../../../service/user_achievement_service.dart';
import '../../theme/theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/badge_image.dart';
import '../../widgets/badge_tile.dart';
import '../../widgets/certificate_card.dart';

// Everything the learner earned: XP, badges and the certificate.
class BadgesScreen extends StatelessWidget {
  const BadgesScreen({
    super.key,
    required this.points,
    required this.badges,
    required this.onOpenQuiz,
    this.certificate,
  });

  final List<QuizPoint> points; // one badge for each quiz
  final List<UserBadge> badges;
  final ValueChanged<QuizPoint> onOpenQuiz;
  final Certificate? certificate;

  // null while the badge is locked
  UserBadge? badgeOf(QuizPoint point) {
    for (final badge in badges) {
      if (badge.quizId == point.quiz.id) return badge;
    }
    return null;
  }

  // "Earned with 9 of 10 on 25/12/2026", or how to earn it
  String badgeMessage(QuizPoint point, UserBadge? badge) {
    final quiz = point.quiz;
    final total = quiz.questions.length;
    if (badge == null) {
      return 'Get ${quiz.passCount} of $total right in this quiz '
          'to earn the badge.';
    }
    final attempt = quiz.attempts.firstWhere((a) => a.id == badge.attemptId);
    final date = badge.earnedAt;
    return 'Earned with ${attempt.correctCount} of $total '
        'on ${date.day}/${date.month}/${date.year}';
  }

  void onBadgeTap(BuildContext context, QuizPoint point) {
    final badge = badgeOf(point);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.background,
      isScrollControlled: true, // as tall as its content
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
          child: Column(
            children: [
              BadgeImage(size: 120, earned: badge != null),
              const SizedBox(height: 16),
              Text(
                '${point.title} Badge',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                badgeMessage(point, badge),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: AppTheme.textSub),
              ),
              const SizedBox(height: 24),
              AppButton(
                badge == null ? 'Go to quiz' : 'Close',
                outlined: badge != null,
                onTap: () {
                  Navigator.pop(sheetContext);
                  if (badge == null) onOpenQuiz(point);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildHeading(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
    );
  }

  Widget buildTotalXp() {
    final quizzes = [for (final point in points) point.quiz];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '${UserAchievementService().totalExp(quizzes)}',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            ),
          ),
          const Text(
            'Total XP',
            style: TextStyle(fontSize: 14, color: AppTheme.textSub),
          ),
        ],
      ),
    );
  }

  // 3 in a row. A Wrap lets a tile grow when the text is large.
  Widget buildGrid(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) => Wrap(
        runSpacing: 8,
        children: [
          for (final point in points)
            SizedBox(
              width: constraints.maxWidth / 3,
              child: BadgeTile(
                title: point.title,
                earned: badgeOf(point) != null,
                onTap: () => onBadgeTap(context, point),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final earnedCount = points.where((p) => badgeOf(p) != null).length;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Badges'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          buildTotalXp(),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: buildHeading('Your badges')),
              Text(
                '$earnedCount of ${points.length}',
                style: const TextStyle(color: AppTheme.textSub),
              ),
            ],
          ),
          const SizedBox(height: 8),
          buildGrid(context),
          const SizedBox(height: 24),
          buildHeading('Certificate'),
          const SizedBox(height: 12),
          CertificateCard(certificate: certificate),
        ],
      ),
    );
  }
}
