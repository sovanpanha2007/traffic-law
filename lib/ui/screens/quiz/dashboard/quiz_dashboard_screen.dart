import 'package:flutter/material.dart';

import '../../../../model/achievement/user_badge.dart';
import '../../../../model/quiz/question.dart';
import '../../../../model/quiz/quiz.dart';
import '../../../../model/quiz/quiz_attempt.dart';
import '../../../../model/quiz/user_answer.dart';
import '../../../../service/user_achievement_service.dart';
import '../../../../service/user_progress_service.dart';
import '../../../theme/theme.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/attempt_stats_card.dart';
import '../../../widgets/wrong_answer_tile.dart';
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

  void onQuizFinished(QuizAttempt attempt) {
    setState(() {
      quiz = UserProgressService().recordAttempt(quiz, attempt);
    });
  }

  void onReceiveBadge() {
    setState(() {
      badges = UserAchievementService().awardBadge(
        earned: badges,
        quiz: quiz,
        attempt: UserProgressService().latestAttempt(quiz)!,
        earnedAt: DateTime.now(),
      );
    });
  }

  void onAttemptQuiz() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuestionScreen(
          quiz: quiz,
          onFinished: onQuizFinished,
          onReceiveBadge: onReceiveBadge,
        ),
      ),
    );
  }

  void onReview(Question question, String? selectedOptionId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReviewScreen(
          question: question,
          selectedOptionId: selectedOptionId,
        ),
      ),
    );
  }

  // A question is wrong if it has no answer (time ran out) or a wrong one.
  List<Widget> buildWrongTiles(List<UserAnswer> review) {
    List<Widget> tiles = [];
    for (final question in quiz.questions) {
      UserAnswer? answer;
      for (final a in review) {
        if (a.questionId == question.id) answer = a;
      }
      if (answer != null && answer.isCorrect) continue;
      final selectedOptionId = answer?.selectedOptionId;
      tiles.add(
        WrongAnswerTile(
          text: question.text,
          onTap: () => onReview(question, selectedOptionId),
        ),
      );
    }
    if (tiles.isEmpty) tiles.add(const Text('No wrong answers'));
    return tiles;
  }

  List<Widget> buildResult(QuizAttempt attempt) {
    final total = quiz.questions.length;
    final correct = attempt.correctCount;
    return [
      AttemptStatsCard(
        percent: total == 0 ? 0 : correct * 100 ~/ total,
        exp: UserAchievementService().attemptExp(quiz, attempt),
        correct: correct,
        wrong: total - correct,
      ),
      const SizedBox(height: 16),
      const Text(
        'Wrong Answers',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      ...buildWrongTiles(UserProgressService().latestReview(quiz)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final attempt = UserProgressService().latestAttempt(quiz);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Traffic Law Quiz'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('Attempts: ${quiz.attempts.length}')),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (badges.isNotEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    Icon(Icons.emoji_events, color: AppTheme.weak),
                    SizedBox(width: 8),
                    Text('Badge earned'),
                  ],
                ),
              ),
            Expanded(
              child: attempt == null
                  ? const Center(child: Text('No results yet'))
                  : ListView(children: buildResult(attempt)),
            ),
            const SizedBox(height: 16),
            AppButton('Attempt Quiz', onTap: onAttemptQuiz),
          ],
        ),
      ),
    );
  }
}
