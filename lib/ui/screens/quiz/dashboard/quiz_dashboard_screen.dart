import 'package:flutter/material.dart';

import '../../../../model/achievement/user_badge.dart';
import '../../../../model/quiz/quiz.dart';
import '../../../../model/quiz/quiz_attempt.dart';
import '../../../../service/user_achievement_service.dart';
import '../../../../service/user_progress_service.dart';
import '../../../theme/theme.dart';
import '../../../widgets/app_button.dart';
import '../question/question_screen.dart';

class QuizDashboardScreen extends StatefulWidget {
  const QuizDashboardScreen({super.key, required this.quiz});

  final Quiz quiz;

  @override
  State<QuizDashboardScreen> createState() => _QuizDashboardScreenState();
}

class _QuizDashboardScreenState extends State<QuizDashboardScreen> {
  late Quiz quiz = widget.quiz;
  List<UserBadge> badges = [];
  QuizAttempt? lastAttempt;

  void onQuizFinished(QuizAttempt attempt) {
    setState(() {
      quiz = UserProgressService().recordAttempt(quiz, attempt);
      lastAttempt = attempt;
    });
  }

  void onReceiveBadge() {
    setState(() {
      badges = UserAchievementService().awardBadge(
        earned: badges,
        quiz: quiz,
        attempt: lastAttempt!,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Traffic Law Quiz'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Attempts: ${quiz.attempts.length}'),
            if (badges.isNotEmpty)
              const Row(
                children: [
                  Icon(Icons.emoji_events, color: AppTheme.weak),
                  SizedBox(width: 8),
                  Text('Badge earned'),
                ],
              ),
            const SizedBox(height: 16),
            const Expanded(child: Center(child: Text('No results yet'))),
            AppButton('Attempt Quiz', onTap: onAttemptQuiz),
          ],
        ),
      ),
    );
  }
}
