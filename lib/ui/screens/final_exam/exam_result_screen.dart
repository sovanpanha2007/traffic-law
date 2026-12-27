import 'package:flutter/material.dart';

import '../../../model/quiz/question.dart';
import '../../../model/quiz/quiz.dart';
import '../../../model/quiz/quiz_attempt.dart';
import '../../theme/theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/review_tile.dart';
import '../../widgets/score_circle.dart';
import '../../widgets/section_heading.dart';
import '../quiz/review/review_screen.dart';

// The result of one try at the final exam, passed or failed, and its mistakes.
class ExamResultScreen extends StatelessWidget {
  const ExamResultScreen({
    super.key,
    required this.exam,
    required this.attempt,
  });

  final Quiz exam;
  final QuizAttempt attempt;

  // Wrong or not answered (the time ran out), in the order of the exam.
  List<Question> get _mistakes {
    final correctIds = {
      for (final answer in attempt.answers)
        if (answer.isCorrect) answer.questionId,
    };
    return [
      for (final question in exam.questions)
        if (!correctIds.contains(question.id)) question,
    ];
  }

  // null = not answered
  String? _selectedOptionId(Question question) {
    for (final answer in attempt.answers) {
      if (answer.questionId == question.id) return answer.selectedOptionId;
    }
    return null;
  }

  void _review(BuildContext context, Question question) {
    // A second quick tap must not open the question twice.
    if (ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ReviewScreen(
          question: question,
          selectedOptionId: _selectedOptionId(question),
          onMarkReviewed: null, // the exam does not track reviewed questions
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final passed = exam.isPassedBy(attempt);
    final mistakes = _mistakes;
    final color = passed ? AppTheme.correct : AppTheme.wrong;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false, // Continue is the way out
        title: const Text('Exam result'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
        children: [
          Center(
            child: ScoreCircle(
              correct: attempt.correctCount,
              total: exam.questions.length,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(passed ? Icons.check_circle : Icons.cancel, color: color),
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
          const SizedBox(height: 24),
          SectionHeading(
            mistakes.isEmpty
                ? 'No mistakes'
                : 'Your mistakes (${mistakes.length})',
          ),
          for (final question in mistakes)
            ReviewTile(
              text: question.text,
              reviewed: false,
              onTap: () => _review(context, question),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: AppButton('Continue', onTap: () => Navigator.pop(context)),
      ),
    );
  }
}
