import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../model/quiz/question.dart';
import '../../../../model/quiz/quiz.dart';
import '../../../../model/quiz/quiz_attempt.dart';
import '../../../../service/user_progress_service.dart';
import '../../../theme/theme.dart';
import '../../../widgets/answer_option_tile.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/quiz_timer.dart';
import '../result/fail_screen.dart';
import '../result/pass_screen.dart';

class QuestionScreen extends StatefulWidget {
  const QuestionScreen({
    super.key,
    required this.quiz,
    required this.onFinished,
    required this.onReceiveBadge,
  });

  final Quiz quiz;
  final ValueChanged<QuizAttempt> onFinished;
  final VoidCallback onReceiveBadge;

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  final UserProgressService service = UserProgressService();
  late QuizAttempt attempt;
  int currentIndex = 0;
  String? selectedOptionId; // null = not answered yet
  late int secondsLeft = widget.quiz.timeLimit.inSeconds;
  Timer? timer;
  bool finished = false;
  bool quitDialogOpen = false;

  @override
  void initState() {
    super.initState();
    attempt = service.startAttempt(
      attemptId: 'attempt-${widget.quiz.attempts.length + 1}',
      quiz: widget.quiz,
      startedAt: DateTime.now(),
    );
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => secondsLeft--);
      if (secondsLeft <= 0) autoSubmit();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Question get question => widget.quiz.questions[currentIndex];

  bool get isLast => currentIndex == widget.quiz.questions.length - 1;

  void onOptionTap(String optionId) {
    if (secondsLeft <= 0 || finished) return;
    final now = DateTime.now();
    // The timer can be paused while the app is in background.
    if (service.isTimeUp(widget.quiz, attempt, now)) {
      autoSubmit();
      return;
    }
    setState(() {
      attempt = service.submitAnswer(
        quiz: widget.quiz,
        attempt: attempt,
        questionId: question.id,
        optionId: optionId,
        answeredAt: now,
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
    if (service.isTimeUp(widget.quiz, attempt, DateTime.now())) {
      autoSubmit();
    } else {
      finishQuiz(DateTime.now());
    }
  }

  // Time is up: unanswered questions count as wrong.
  void autoSubmit() {
    finishQuiz(attempt.startedAt.add(widget.quiz.timeLimit));
  }

  void finishQuiz(DateTime submittedAt) {
    if (finished) return;
    finished = true;
    timer?.cancel();
    final result = service.submitQuiz(
      quiz: widget.quiz,
      attempt: attempt,
      submittedAt: submittedAt,
    );
    widget.onFinished(result);
    if (!mounted) return;
    // Close the quit dialog first so the next pop leaves the question screen.
    if (quitDialogOpen) {
      quitDialogOpen = false;
      Navigator.pop(context);
    }
    final correct = result.correctCount;
    final total = widget.quiz.questions.length;
    final passed = widget.quiz.isPassedBy(result);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => passed
            ? PassScreen(
                correct: correct,
                total: total,
                onReceiveBadge: () {
                  widget.onReceiveBadge();
                  Navigator.pop(context);
                },
              )
            : FailScreen(correct: correct, total: total),
      ),
    );
  }

  Future<void> confirmQuit() async {
    quitDialogOpen = true;
    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Quit quiz?'),
        content: const Text('Your answers will not be saved.'),
        actions: [
          TextButton(
            onPressed: () {
              quitDialogOpen = false;
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (finished) return;
              quitDialogOpen = false;
              Navigator.pop(dialogContext);
              timer?.cancel();
              Navigator.pop(context);
            },
            child: const Text('Quit'),
          ),
        ],
      ),
    );
    quitDialogOpen = false;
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

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) confirmQuit();
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          title: Text(
            'Question ${currentIndex + 1} of ${widget.quiz.questions.length}',
          ),
          actions: [QuizTimer(secondsLeft: secondsLeft)],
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
      ),
    );
  }
}
