import 'package:flutter/material.dart';

import '../../../../model/achievement/user_badge.dart';
import '../../../../model/learning/learning_point.dart';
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
import '../../badges/badges_screen.dart';
import '../question/question_screen.dart';
import '../review/review_screen.dart';

class QuizDashboardScreen extends StatefulWidget {
  const QuizDashboardScreen({super.key, required this.quiz});

  final Quiz quiz;

  @override
  State<QuizDashboardScreen> createState() => _QuizDashboardScreenState();
}

class _QuizDashboardScreenState extends State<QuizDashboardScreen> {
  late Quiz quiz = widget.quiz;
  List<UserBadge> badges = [];
  Set<String> reviewedIds = {}; // wrong questions already reviewed
  bool showReviewed = false;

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
      reviewedIds = {};
      showReviewed = false;
    });
  }

  void onAttemptQuiz() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            QuestionScreen(quiz: quiz, onFinished: onQuizFinished),
      ),
    );
  }

  void onOpenBadges() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BadgesScreen(
          // The only quiz so far. The roadmap will give the full list.
          points: [QuizPoint(id: quiz.id, title: 'Traffic Law', quiz: quiz)],
          badges: badges,
          onOpenQuiz: (point) => Navigator.pop(context),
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
    setState(() => reviewedIds = {...reviewedIds, questionId});
  }

  // A question is wrong if it has no answer (time ran out) or a wrong one.
  List<Question> wrongQuestions(QuizAttempt attempt) {
    final correctIds = [
      for (final answer in attempt.answers)
        if (answer.isCorrect) answer.questionId,
    ];
    return [
      for (final question in quiz.questions)
        if (!correctIds.contains(question.id)) question,
    ];
  }

  Widget buildHeading(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
    );
  }

  Widget buildStart() {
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
    final index = quiz.attempts.indexWhere((a) => a.id == badge.attemptId);
    final correct = quiz.attempts[index].correctCount;
    return 'Earned on attempt ${index + 1} '
        'with $correct of ${quiz.questions.length}';
  }

  Widget buildBadge(UserBadge badge) {
    return Row(
      children: [
        const BadgeImage(size: 72),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildHeading('Traffic Law Badge'),
              Text(
                badgeMessage(badge),
                style: const TextStyle(fontSize: 16, color: AppTheme.textSub),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> buildReviewList(List<Question> left, List<Question> reviewed) {
    return [
      if (left.isNotEmpty)
        Row(
          children: [
            Expanded(child: buildHeading('Questions to review')),
            Text(
              '${left.length} left',
              style: const TextStyle(color: AppTheme.textSub),
            ),
          ],
        )
      else if (reviewed.isNotEmpty)
        buildHeading('All mistakes reviewed')
      else
        buildHeading('No mistakes'),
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
          onTap: () => setState(() => showReviewed = !showReviewed),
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
        actions: [
          IconButton(
            tooltip: 'Badges',
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: onOpenBadges,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: attempt == null
            ? buildStart()
            : ListView(
                children: [
                  ScoreSummary(
                    quiz: quiz,
                    correct: attempt.correctCount,
                    message: scoreMessage(attempt),
                  ),
                  const SizedBox(height: 24),
                  if (badges.isNotEmpty) ...[
                    buildBadge(badges.first),
                    const SizedBox(height: 24),
                  ],
                  ...buildReviewList(left, reviewed),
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
