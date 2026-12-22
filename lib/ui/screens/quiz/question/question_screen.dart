import 'package:flutter/material.dart';

import '../../../../model/quiz/question.dart';
import '../../../../model/quiz/quiz.dart';
import '../../../../model/quiz/quiz_attempt.dart';
import '../../../../service/user_progress_service.dart';
import '../../../theme/theme.dart';
import '../../../widgets/answer_option_tile.dart';
import '../../../widgets/app_button.dart';

class QuestionScreen extends StatefulWidget {
  const QuestionScreen({
    super.key,
    required this.quiz,
    required this.onFinished,
  });

  final Quiz quiz;
  final ValueChanged<QuizAttempt> onFinished;

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  final UserProgressService service = UserProgressService();
  late QuizAttempt attempt;
  int currentIndex = 0;
  String? selectedOptionId; // null = not answered yet

  @override
  void initState() {
    super.initState();
    attempt = service.startAttempt(
      attemptId: 'attempt-${widget.quiz.attempts.length + 1}',
      quiz: widget.quiz,
      startedAt: DateTime.now(),
    );
  }

  Question get question => widget.quiz.questions[currentIndex];

  bool get isLast => currentIndex == widget.quiz.questions.length - 1;

  void onOptionTap(String optionId) {
    setState(() {
      attempt = service.submitAnswer(
        quiz: widget.quiz,
        attempt: attempt,
        questionId: question.id,
        optionId: optionId,
        answeredAt: DateTime.now(),
      );
      selectedOptionId = optionId;
    });
  }

  void onNext() {
    setState(() {
      currentIndex++;
      selectedOptionId = null;
    });
  }

  void onFinish() {
    final finished = service.submitQuiz(
      quiz: widget.quiz,
      attempt: attempt,
      submittedAt: DateTime.now(),
    );
    widget.onFinished(finished);
    Navigator.pop(context);
  }

  AnswerState stateOf(AnswerOption option) {
    if (selectedOptionId == null) return AnswerState.normal;
    if (option.id == question.correctOptionId) return AnswerState.correct;
    if (option.id == selectedOptionId) return AnswerState.wrong;
    return AnswerState.normal;
  }

  @override
  Widget build(BuildContext context) {
    final answered = selectedOptionId != null;

    List<Widget> optionTiles = [];
    for (int i = 0; i < question.options.length; i++) {
      final option = question.options[i];
      optionTiles.add(
        AnswerOptionTile(
          number: i + 1,
          text: option.text,
          state: stateOf(option),
          onTap: answered ? null : () => onOptionTap(option.id),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: Text(
          'Question ${currentIndex + 1} of ${widget.quiz.questions.length}',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(question.text, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            ...optionTiles,
            if (answered) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb_outline),
                    const SizedBox(width: 12),
                    Expanded(child: Text(question.explanation)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                isLast ? 'Finish' : 'Next',
                onTap: isLast ? onFinish : onNext,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
