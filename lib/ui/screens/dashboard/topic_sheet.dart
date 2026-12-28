import 'package:flutter/material.dart';

import '../../../model/learning/learning_point.dart';
import '../../../model/learning/learning_progress.dart';
import '../../../service/user_progress_service.dart';
import '../../widgets/badge_image.dart';
import '../../widgets/section_heading.dart';

// The quizzes of one topic: badge, latest score, and a tap to take it again.
class TopicSheet extends StatelessWidget {
  const TopicSheet({
    super.key,
    required this.title,
    required this.quizzes,
    required this.progress,
    required this.canOpen,
    required this.onOpenQuiz,
  });

  final String title;
  final List<QuizPoint> quizzes; // with their saved attempts
  final List<LearningProgress> progress;
  final bool Function(QuizPoint quiz) canOpen; // reached on the roadmap
  final ValueChanged<QuizPoint> onOpenQuiz;

  String messageOf(QuizPoint point) {
    if (!canOpen(point)) return 'Locked';
    final attempt = UserProgressService().latestAttempt(point.quiz);
    if (attempt != null) {
      return 'Last score: ${attempt.correctCount} of '
          '${point.quiz.questions.length}. Retake quiz';
    }
    // Passed before the app kept attempts, or never tried.
    return UserProgressService().isPointCompleted(point.id, progress)
        ? 'Passed. Retake quiz'
        : 'Start quiz';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeading(title),
            const SizedBox(height: 8),
            for (final point in quizzes)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: BadgeImage(
                  path: point.quiz.imagePath,
                  size: 48,
                  earned: UserProgressService().isPointCompleted(
                    point.id,
                    progress,
                  ),
                ),
                title: Text(point.title),
                subtitle: Text(messageOf(point)),
                enabled: canOpen(point),
                onTap: () => onOpenQuiz(point),
              ),
          ],
        ),
      ),
    );
  }
}
