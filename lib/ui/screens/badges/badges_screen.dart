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

  // "9 of 10" from the attempt that earned the badge
  String scoreOf(QuizPoint point, UserBadge badge) {
    final quiz = point.quiz;
    final attempt = quiz.attempts.firstWhere((a) => a.id == badge.attemptId);
    return '${attempt.correctCount} of ${quiz.questions.length}';
  }

  // "Earned with 9 of 10 on 25/12/2026", or how to earn it
  String badgeMessage(QuizPoint point, UserBadge? badge) {
    final quiz = point.quiz;
    if (badge == null) {
      return 'Get ${quiz.passCount} of ${quiz.questions.length} right in this quiz '
          'to earn the badge.';
    }
    final date = badge.earnedAt;
    return 'Earned with ${scoreOf(point, badge)} '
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

  // The top bar goes on into this block, so XP and progress stand out.
  Widget buildHeader(int earnedCount) {
    final quizzes = [for (final point in points) point.quiz];
    const small = TextStyle(fontSize: 16, color: Colors.white);
    return Container(
      color: AppTheme.primary,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total XP', style: small),
          Text(
            '${UserAchievementService().totalExp(quizzes)}',
            style: const TextStyle(
              fontSize: 40,
              height: 1.2,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          buildRoadLine(earnedCount),
          const SizedBox(height: 8),
          Text('$earnedCount of ${points.length} badges', style: small),
        ],
      ),
    );
  }

  // The dashes of a road, one for each badge. Earned ones are white.
  Widget buildRoadLine(int earnedCount) {
    return Row(
      spacing: 6,
      children: [
        for (var i = 0; i < points.length; i++)
          Expanded(
            child: Container(
              height: 6,
              color: i < earnedCount ? Colors.white : AppTheme.primaryLight,
            ),
          ),
      ],
    );
  }

  Widget buildTile(BuildContext context, QuizPoint point) {
    final badge = badgeOf(point);
    return BadgeTile(
      title: point.title,
      score: badge == null ? null : scoreOf(point, badge),
      onTap: () => onBadgeTap(context, point),
    );
  }

  // Rows of 3 cards. The cards in a row are as tall as the tallest one.
  Widget buildGrid(BuildContext context) {
    return Column(
      spacing: 8,
      children: [
        for (var start = 0; start < points.length; start += 3)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (var i = start; i < start + 3; i++)
                  Expanded(
                    child: i < points.length
                        ? buildTile(context, points[i])
                        : const SizedBox(),
                  ),
              ],
            ),
          ),
      ],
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
        scrolledUnderElevation: 0,
        title: const Text('Badges'),
      ),
      body: ListView(
        children: [
          buildHeader(earnedCount),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                buildHeading('Your badges'),
                const SizedBox(height: 8),
                buildGrid(context),
                const SizedBox(height: 16),
                buildHeading('Certificate'),
                const SizedBox(height: 8),
                CertificateCard(
                  certificate: certificate,
                  quizzesLeft: points.length - earnedCount,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
