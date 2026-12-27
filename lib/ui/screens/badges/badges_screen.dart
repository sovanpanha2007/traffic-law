import 'package:flutter/material.dart';

import '../../../model/achievement/certificate.dart';
import '../../../model/achievement/user_badge.dart';
import '../../../model/learning/learning_point.dart';
import '../../../model/quiz/quiz.dart';
import '../../../service/user_achievement_service.dart';
import '../../theme/theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/badge_image.dart';
import '../../widgets/badge_tile.dart';
import '../../widgets/certificate_card.dart';
import '../../widgets/section_heading.dart';

// Everything the learner earned: XP, badges and the certificate.
class BadgesScreen extends StatelessWidget {
  const BadgesScreen({
    super.key,
    required this.points,
    required this.badges,
    required this.onOpenQuiz,
    required this.canOpenQuiz,
    required this.onOpenRoadmap,
    this.certificate,
  });

  final List<QuizPoint> points; // one badge for each quiz
  final List<UserBadge> badges;
  final ValueChanged<QuizPoint> onOpenQuiz;
  final bool Function(QuizPoint point) canOpenQuiz; // reached on the roadmap
  final VoidCallback onOpenRoadmap;
  final Certificate? certificate;

  int get totalXp {
    List<Quiz> quizzes = [];
    for (final point in points) {
      quizzes.add(point.quiz);
    }
    return UserAchievementService().totalExp(quizzes);
  }

  int get earnedCount {
    int count = 0;
    for (final point in points) {
      if (badgeOf(point) != null) {
        count++;
      }
    }
    return count;
  }

  // null while the badge is locked
  UserBadge? badgeOf(QuizPoint point) {
    for (final badge in badges) {
      if (badge.quizId == point.quiz.id) {
        return badge;
      }
    }
    return null;
  }

  // "9 of 10" from the attempt that earned the badge, null while locked
  String? scoreOf(QuizPoint point) {
    final badge = badgeOf(point);
    if (badge == null) return null;
    for (final attempt in point.quiz.attempts) {
      if (attempt.id == badge.attemptId) {
        return '${attempt.correctCount} of ${point.quiz.questions.length}';
      }
    }
    return 'Earned'; // passed before the app kept attempts
  }

  // "Earned with 9 of 10 on 25/12/2026", or how to earn it
  String messageOf(QuizPoint point) {
    final badge = badgeOf(point);
    if (badge == null && !canOpenQuiz(point)) {
      return 'Finish the steps before this quiz on the roadmap first.';
    }
    if (badge == null) {
      return 'Get ${point.quiz.passCount} of ${point.quiz.questions.length} '
          'right in this quiz to earn the badge.';
    }
    final date = badge.earnedAt;
    final day = '${date.day}/${date.month}/${date.year}';
    if (badge.attemptId == null) return 'Earned on $day';
    return 'Earned with ${scoreOf(point)} on $day';
  }

  void onBadgeTap(BuildContext context, QuizPoint point) {
    final canOpen = canOpenQuiz(point);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.background,
      isScrollControlled: true, // as tall as its content
      builder: (sheetContext) => _BadgeDetails(
        imagePath: point.quiz.imagePath,
        title: '${point.title} Badge',
        message: messageOf(point),
        earned: badgeOf(point) != null,
        onClose: () {
          Navigator.pop(sheetContext);
        },
        buttonLabel: canOpen ? 'Go to quiz' : 'Go to roadmap',
        onButton: () {
          Navigator.pop(sheetContext);
          if (canOpen) {
            onOpenQuiz(point);
          } else {
            onOpenRoadmap();
          }
        },
      ),
    );
  }

  // Rows of 3 cards. The last row is filled up with empty places.
  List<Widget> badgeRows(BuildContext context) {
    List<Widget> rows = [];
    for (int start = 0; start < points.length; start += 3) {
      List<Widget> cards = [];
      for (int i = start; i < start + 3; i++) {
        if (i > start) {
          cards.add(const SizedBox(width: 8));
        }
        if (i < points.length) {
          final point = points[i];
          cards.add(
            Expanded(
              child: BadgeTile(
                imagePath: point.quiz.imagePath,
                title: point.title,
                score: scoreOf(point),
                onTap: () => onBadgeTap(context, point),
              ),
            ),
          );
        } else {
          cards.add(const Expanded(child: SizedBox()));
        }
      }
      rows.add(Row(children: cards));
      rows.add(const SizedBox(height: 8));
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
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
          _BadgesHeader(
            totalXp: totalXp,
            earned: earnedCount,
            total: points.length,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeading('Your badges'),
                const SizedBox(height: 8),
                ...badgeRows(context),
                const SizedBox(height: 8),
                const SectionHeading('Certificate'),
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

// The top bar goes on into this block, so XP and progress stand out.
class _BadgesHeader extends StatelessWidget {
  const _BadgesHeader({
    required this.totalXp,
    required this.earned,
    required this.total,
  });

  final int totalXp;
  final int earned;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.primary,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total XP',
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
          Text(
            '$totalXp',
            style: const TextStyle(
              fontSize: 40,
              height: 1.2,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          // The dashes of a road, one for each badge. Earned ones are white.
          Row(
            children: [
              for (int i = 0; i < total; i++)
                Expanded(
                  child: Container(
                    height: 6,
                    margin: EdgeInsets.only(right: i == total - 1 ? 0 : 6),
                    color: i < earned ? Colors.white : AppTheme.primaryLight,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$earned of $total badges',
            style: const TextStyle(fontSize: 16, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

// What opens from the bottom when a badge is tapped.
class _BadgeDetails extends StatelessWidget {
  const _BadgeDetails({
    required this.imagePath,
    required this.title,
    required this.message,
    required this.earned,
    required this.onClose,
    required this.buttonLabel,
    required this.onButton,
  });

  final String? imagePath; // the badge picture
  final String title;
  final String message;
  final bool earned;
  final VoidCallback onClose;
  final String buttonLabel; // while the badge is locked
  final VoidCallback onButton;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
        child: Column(
          children: [
            BadgeImage(path: imagePath, size: 120, earned: earned),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: AppTheme.textSub),
            ),
            const SizedBox(height: 24),
            if (earned)
              AppButton('Close', outlined: true, onTap: onClose)
            else
              AppButton(buttonLabel, onTap: onButton),
          ],
        ),
      ),
    );
  }
}
