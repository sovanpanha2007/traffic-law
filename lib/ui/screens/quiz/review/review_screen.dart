import 'package:flutter/material.dart';

import '../../../../model/quiz/question.dart';
import '../../../theme/theme.dart';
import '../../../widgets/answer_option_tile.dart';
import '../../../widgets/answer_options.dart';
import '../../../widgets/explanation_box.dart';
import '../../../widgets/question_prompt.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({
    super.key,
    required this.question,
    required this.selectedOptionId, // null = not answered
  });

  final Question question;
  final String? selectedOptionId;

  AnswerState stateOf(AnswerOption option) {
    if (option.id == question.correctOptionId) return AnswerState.correct;
    if (option.id == selectedOptionId) return AnswerState.wrong;
    return AnswerState.normal;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Review'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            QuestionPrompt(question: question),
            const SizedBox(height: 16),
            if (selectedOptionId == null)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Icon(Icons.help_outline, color: AppTheme.weak),
                    SizedBox(width: 8),
                    Text('Not answered'),
                  ],
                ),
              ),
            AnswerOptions(
              options: question.options,
              stateOf: stateOf,
              onOptionTap: null,
            ),
            ExplanationBox(text: question.explanation),
          ],
        ),
      ),
    );
  }
}
