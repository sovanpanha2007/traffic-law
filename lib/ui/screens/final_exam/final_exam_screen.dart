import 'dart:math';

import 'package:flutter/material.dart';

import '../../../model/learning/learning_topic.dart';
import '../../../model/quiz/quiz.dart';
import '../../../service/user_progress_service.dart';
import '../../theme/theme.dart';
import '../../widgets/app_button.dart';
import 'exam_question_screen.dart';

// The page behind the last circle of the roadmap: the rules and Start exam.
class FinalExamScreen extends StatelessWidget {
  const FinalExamScreen({super.key, required this.topics});

  final List<LearningTopic> topics;

  // Every try gets new questions.
  Quiz _newExam() => UserProgressService().buildExam(topics, Random());

  void _start(BuildContext context) {
    // A second quick tap must not open a second exam.
    if (ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ExamQuestionScreen(exam: _newExam()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final exam = _newExam(); // only its size and limits are shown
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Final exam'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
        children: [
          Text(
            '${exam.questions.length} questions',
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            ),
          ),
          Text(
            'You have ${exam.timeLimit.inMinutes} minutes. '
            'Get ${exam.passCount} right to pass.',
            style: const TextStyle(fontSize: 16, color: AppTheme.textSub),
          ),
          const SizedBox(height: 16),
          const Text(
            'Finish it in one go. If you leave, your answers are lost. '
            'You see the result at the end.',
            style: TextStyle(fontSize: 16, color: AppTheme.textSub),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: AppButton('Start exam', onTap: () => _start(context)),
      ),
    );
  }
}
