import 'package:flutter/material.dart';

import '../../../model/quiz/quiz.dart';
import '../../../model/quiz/quiz_attempt.dart';
import '../../theme/theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/score_circle.dart';

// The result of one try at the final exam, passed or failed.
class ExamResultScreen extends StatelessWidget {
  const ExamResultScreen({
    super.key,
    required this.exam,
    required this.attempt,
  });

  final Quiz exam;
  final QuizAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final passed = exam.isPassedBy(attempt);
    final color = passed ? AppTheme.correct : AppTheme.wrong;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false, // Continue is the way out
        title: const Text('Exam result'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              ScoreCircle(
                correct: attempt.correctCount,
                total: exam.questions.length,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    passed ? Icons.check_circle : Icons.cancel,
                    color: color,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    passed ? 'Passed' : 'Failed',
                    style: TextStyle(fontSize: 20, color: color),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                passed
                    ? 'You passed the final exam.'
                    : 'You need ${exam.passCount} right to pass.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: AppTheme.textSub),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: AppButton('Continue', onTap: () => Navigator.pop(context)),
      ),
    );
  }
}
