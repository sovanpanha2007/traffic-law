import 'dart:async';

import 'package:flutter/material.dart';

import '../../../model/quiz/question.dart';
import '../../../model/quiz/quiz.dart';
import '../../../model/quiz/quiz_attempt.dart';
import '../../../service/user_progress_service.dart';
import '../../theme/theme.dart';
import '../../widgets/answer_option_tile.dart';
import '../../widgets/answer_options.dart';
import '../../widgets/app_button.dart';
import '../../widgets/question_prompt.dart';
import '../../widgets/quiz_timer.dart';
import 'exam_result_screen.dart';

// One try at the final exam. Unlike a quiz, it never tells if an answer is
// right, and answers can be changed until the exam is submitted.
class ExamQuestionScreen extends StatefulWidget {
  const ExamQuestionScreen({
    super.key,
    required this.exam,
    required this.onFinished,
    this.now = DateTime.now,
  });

  final Quiz exam;
  final ValueChanged<QuizAttempt> onFinished;
  final DateTime Function() now; // the clock, replaced in tests

  @override
  State<ExamQuestionScreen> createState() => _ExamQuestionScreenState();
}

class _ExamQuestionScreenState extends State<ExamQuestionScreen> {
  final _service = UserProgressService();
  late QuizAttempt _attempt;
  late final Timer _timer;
  int _index = 0;
  bool _finished = false;
  bool _dialogOpen = false;

  Question get _question => widget.exam.questions[_index];

  bool get _isLast => _index == widget.exam.questions.length - 1;

  bool get _isTimeUp => _service.isTimeUp(widget.exam, _attempt, widget.now());

  // Read from the clock, so time spent in the background counts too.
  int get _secondsLeft {
    final used = widget.now().difference(_attempt.startedAt);
    final left = (widget.exam.timeLimit - used).inSeconds;
    return left < 0 ? 0 : left;
  }

  // null = not answered yet
  String? get _selectedOptionId {
    for (final answer in _attempt.answers) {
      if (answer.questionId == _question.id) return answer.selectedOptionId;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _attempt = _service.startAttempt(
      attemptId: 'final-exam-attempt',
      quiz: widget.exam,
      startedAt: widget.now(),
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _tick() {
    if (_isTimeUp) {
      _finish();
    } else {
      setState(() {}); // shows the new time
    }
  }

  void _select(String optionId) {
    if (_finished) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (_isTimeUp) {
      _finish();
      return;
    }
    setState(() {
      _attempt = _service.submitAnswer(
        quiz: widget.exam,
        attempt: _attempt,
        questionId: _question.id,
        optionId: optionId,
        answeredAt: widget.now(),
      );
    });
  }

  // Next, or Submit on the last question
  void _onNext() {
    if (_selectedOptionId == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Pick an answer first.'),
            duration: Duration(seconds: 2),
          ),
        );
    } else if (_isLast) {
      _submit();
    } else {
      _goTo(_index + 1);
    }
  }

  void _goTo(int index) => setState(() => _index = index);

  Future<void> _submit() async {
    final confirmed = await _confirm(
      title: 'Submit exam?',
      message: "You can't change your answers after this.",
      action: 'Submit',
    );
    if (confirmed) _finish();
  }

  Future<void> _quit() async {
    final confirmed = await _confirm(
      title: 'Quit exam?',
      message: 'Your answers will not be saved.',
      action: 'Quit',
    );
    if (!confirmed || !mounted) return;
    _finished = true; // no result while the screen closes
    _timer.cancel();
    Navigator.pop(context);
  }

  // false when cancelled, or when the time ran out while the dialog was open
  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
  }) async {
    if (_dialogOpen || _finished) return false;
    _dialogOpen = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(action),
          ),
        ],
      ),
    );
    _dialogOpen = false;
    return confirmed == true && !_finished;
  }

  // Once the time is up, questions without an answer count as wrong.
  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    _timer.cancel();
    final result = _service.submitQuiz(
      quiz: widget.exam,
      attempt: _attempt,
      submittedAt: _isTimeUp
          ? _attempt.startedAt.add(widget.exam.timeLimit)
          : widget.now(),
    );
    widget.onFinished(result);
    // Closed first, so the result replaces the question and not the dialog.
    if (_dialogOpen) Navigator.pop(context);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ExamResultScreen(exam: widget.exam, attempt: result),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedOptionId = _selectedOptionId;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _quit();
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          title: Text(
            'Question ${_index + 1} of ${widget.exam.questions.length}',
          ),
          actions: [QuizTimer(secondsLeft: _secondsLeft)],
        ),
        body: SingleChildScrollView(
          key: ValueKey(_index), // each question starts at the top
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              QuestionPrompt(question: _question),
              const SizedBox(height: 16),
              AnswerOptions(
                options: _question.options,
                stateOf: (option) => option.id == selectedOptionId
                    ? AnswerState.selected
                    : AnswerState.normal,
                onOptionTap: _select,
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  'Back',
                  outlined: true,
                  onTap: _index == 0 ? null : () => _goTo(_index - 1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  _isLast ? 'Submit' : 'Next',
                  outlined: selectedOptionId == null, // solid once answered
                  onTap: _onNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
