import 'package:flutter/material.dart';

import '../../../../model/quiz/quiz.dart';
import '../../../../model/quiz/quiz_attempt.dart';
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

  void onQuizFinished(QuizAttempt attempt) {
    setState(() {
      quiz = UserProgressService().recordAttempt(quiz, attempt);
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
            const SizedBox(height: 16),
            const Expanded(child: Center(child: Text('No results yet'))),
            AppButton('Attempt Quiz', onTap: onAttemptQuiz),
          ],
        ),
      ),
    );
  }
}
