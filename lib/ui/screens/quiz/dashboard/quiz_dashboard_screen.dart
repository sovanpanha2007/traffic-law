import 'package:flutter/material.dart';

import '../../../../model/achievement/user_badge.dart';
import '../../../../model/learning/learning_point.dart';
import '../../../../model/learning/learning_progress.dart';
import '../../../../model/quiz/question.dart';
import '../../../../model/quiz/quiz.dart';
import '../../../../model/quiz/quiz_attempt.dart';
import '../../../../service/user_achievement_service.dart';
import '../../../../service/user_progress_service.dart';
import '../../../theme/theme.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/badge_image.dart';
import '../../../widgets/review_tile.dart';
import '../../../widgets/score_summary.dart';
import '../../../widgets/section_heading.dart';
import '../question/question_screen.dart';
import '../review/review_screen.dart';

// Saving is the caller's job: onAttempt reports every finished attempt,
// onChanged the progress once the quiz is passed.
class QuizDashboardScreen extends StatefulWidget {
  const QuizDashboardScreen({
    super.key,
    required this.quiz,
    this.point,
    this.progress = const [],
    this.onChanged,
    this.onAttempt,
    this.onReviewLesson,
  });

  final Quiz quiz;
  final QuizPoint? point; // the quiz's place on the roadmap
  final List<LearningProgress> progress;
  final void Function(List<LearningProgress> progress)? onChanged;
  final ValueChanged<QuizAttempt>? onAttempt;
  final VoidCallback? onReviewLesson; // opens the lesson before the quiz

  @override
  State<QuizDashboardScreen> createState() => _QuizDashboardScreenState();
}

class _QuizDashboardScreenState extends State<QuizDashboardScreen> {
  late Quiz quiz = widget.quiz;
  late List<LearningProgress> progress = widget.progress;
  late List<UserBadge> badges = earnedBefore();
  List<String> reviewedIds = []; // wrong questions already reviewed
  bool showReviewed = false;

  // The badge of an earlier visit.
  List<UserBadge> earnedBefore() {
    final point = widget.point;
    if (point == null) return [];
    return UserAchievementService().badgesOf([point], widget.progress);
  }

  void onQuizFinished(QuizAttempt attempt) {
    setState(() {
      quiz = UserProgressService().recordAttempt(quiz, attempt);
      // A pass earns the badge right away; one already earned is kept.
      if (quiz.type == QuizType.topic && quiz.isPassedBy(attempt)) {
        badges = UserAchievementService().awardBadge(
          earned: badges,
          quiz: quiz,
          attempt: attempt,
          earnedAt: attempt.submittedAt!,
        );
      }
      // A new attempt starts a new review list.
      reviewedIds = [];
      showReviewed = false;
    });
    widget.onAttempt?.call(attempt);
    reportProgress(attempt);
  }

  void reportProgress(QuizAttempt attempt) {
    final point = widget.point;
    if (point == null) return;
    final updated = UserProgressService().recordQuizResult(
      progress: progress,
      point: point,
      attempt: attempt,
      completedAt: attempt.submittedAt!,
    );
    // The same list comes back when the quiz failed or was already passed.
    if (identical(updated, progress)) return;
    progress = updated;
    widget.onChanged?.call(updated);
  }

  void onAttemptQuiz() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuestionScreen(
          quiz: quiz,
          onFinished: onQuizFinished,
          onReviewLesson: widget.onReviewLesson,
        ),
      ),
    );
  }

  void onReview(Question question) {
    String? selectedOptionId; // stays null when time ran out
    for (final answer in UserProgressService().latestReview(quiz)) {
      if (answer.questionId == question.id) {
        selectedOptionId = answer.selectedOptionId;
      }
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReviewScreen(
          question: question,
          selectedOptionId: selectedOptionId,
          onMarkReviewed: reviewedIds.contains(question.id)
              ? null
              : () => onMarkReviewed(question.id),
        ),
      ),
    );
  }

  void onMarkReviewed(String questionId) {
    setState(() {
      reviewedIds.add(questionId);
    });
  }

  // A question is wrong if it has no answer (time ran out) or a wrong one.
  List<Question> wrongQuestions(QuizAttempt attempt) {
    List<String> correctIds = [];
    for (final answer in attempt.answers) {
      if (answer.isCorrect) {
        correctIds.add(answer.questionId);
      }
    }

    List<Question> wrong = [];
    for (final question in quiz.questions) {
      if (!correctIds.contains(question.id)) {
        wrong.add(question);
      }
    }
    return wrong;
  }

  // The line under the latest score. After the badge is earned, a failed
  // retry must not say "not passed yet".
  String scoreMessage(QuizAttempt attempt) {
    final need = quiz.passCount;
    if (badges.isEmpty) {
      return quiz.isPassedBy(attempt)
          ? 'Passed'
          : 'Not passed yet. You need $need to pass.';
    }
    final number = quiz.attempts.length;
    return quiz.isPassedBy(attempt)
        ? 'Attempt $number. Passed'
        : 'Attempt $number. Below the $need needed to pass.';
  }

  // "Earned on attempt 2 with 9 of 10"
  String badgeMessage(UserBadge badge) {
    for (int i = 0; i < quiz.attempts.length; i++) {
      final attempt = quiz.attempts[i];
      if (attempt.id == badge.attemptId) {
        return 'Earned on attempt ${i + 1} '
            'with ${attempt.correctCount} of ${quiz.questions.length}';
      }
    }
    return 'Earned'; // passed before the app kept attempts
  }

  List<Widget> reviewList(List<Question> left, List<Question> reviewed) {
    String heading = 'Questions to review';
    if (left.isEmpty) {
      heading = reviewed.isEmpty ? 'No mistakes' : 'All mistakes reviewed';
    }

    return [
      Row(
        children: [
          Expanded(child: SectionHeading(heading)),
          if (left.isNotEmpty)
            Text(
              '${left.length} left',
              style: const TextStyle(color: AppTheme.textSub),
            ),
        ],
      ),
      for (final question in left)
        ReviewTile(
          text: question.text,
          reviewed: false,
          onTap: () => onReview(question),
        ),
      if (reviewed.isNotEmpty)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.check, color: AppTheme.correct),
          title: Text(
            'Reviewed (${reviewed.length})',
            style: const TextStyle(fontSize: 16, color: AppTheme.textSub),
          ),
          trailing: Icon(
            showReviewed ? Icons.expand_less : Icons.expand_more,
            color: AppTheme.textSub,
          ),
          onTap: () {
            setState(() {
              showReviewed = !showReviewed;
            });
          },
        ),
      if (showReviewed)
        for (final question in reviewed)
          ReviewTile(
            text: question.text,
            reviewed: true,
            onTap: () => onReview(question),
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final attempt = UserProgressService().latestAttempt(quiz);
    List<Question> left = [];
    List<Question> reviewed = [];
    if (attempt != null) {
      for (final question in wrongQuestions(attempt)) {
        if (reviewedIds.contains(question.id)) {
          reviewed.add(question);
        } else {
          left.add(question);
        }
      }
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Traffic Law Quiz'),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: attempt == null
            ? _QuizInfo(quiz: quiz)
            : ListView(
                children: [
                  ScoreSummary(
                    quiz: quiz,
                    correct: attempt.correctCount,
                    message: scoreMessage(attempt),
                  ),
                  const SizedBox(height: 24),
                  if (badges.isNotEmpty) ...[
                    _EarnedBadge(
                      imagePath: quiz.imagePath,
                      message: badgeMessage(badges.first),
                    ),
                    const SizedBox(height: 24),
                  ],
                  ...reviewList(left, reviewed),
                ],
              ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: AppButton(
          attempt == null ? 'Start quiz' : 'Try again',
          outlined: left.isNotEmpty, // reviewing comes first
          onTap: onAttemptQuiz,
        ),
      ),
    );
  }
}

// What the learner sees before the first attempt.
class _QuizInfo extends StatelessWidget {
  const _QuizInfo({required this.quiz});

  final Quiz quiz;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Text(
          '${quiz.questions.length} questions',
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
        Text(
          'You have ${quiz.timeLimit.inMinutes} minutes. '
          'Get ${quiz.passCount} right to pass.',
          style: const TextStyle(fontSize: 16, color: AppTheme.textSub),
        ),
      ],
    );
  }
}

class _EarnedBadge extends StatelessWidget {
  const _EarnedBadge({required this.imagePath, required this.message});

  final String? imagePath; // the badge picture
  final String message;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        BadgeImage(path: imagePath, size: 72),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading('Traffic Law Badge'),
              Text(
                message,
                style: const TextStyle(fontSize: 16, color: AppTheme.textSub),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
