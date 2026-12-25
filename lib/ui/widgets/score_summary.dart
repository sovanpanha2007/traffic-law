import 'package:flutter/material.dart';

import '../../model/quiz/quiz.dart';
import '../theme/theme.dart';

// The latest score, and a bar with a mark at the pass score.
class ScoreSummary extends StatelessWidget {
  const ScoreSummary({
    super.key,
    required this.quiz,
    required this.correct,
    required this.message,
  });

  final Quiz quiz;
  final int correct;
  final String message;

  @override
  Widget build(BuildContext context) {
    final total = quiz.questions.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$correct of $total',
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
        Text(
          message,
          style: const TextStyle(fontSize: 16, color: AppTheme.textSub),
        ),
        const SizedBox(height: 12),
        // Each part of the bar is as wide as its number of questions.
        Row(
          children: [
            if (correct > 0)
              Expanded(
                flex: correct,
                child: Container(height: 8, color: AppTheme.primary),
              ),
            if (correct < total)
              Expanded(
                flex: total - correct,
                child: Container(height: 8, color: AppTheme.line),
              ),
          ],
        ),
        // The pass mark, under the bar at 80%.
        Row(
          children: [
            const Expanded(
              flex: Quiz.passPercent,
              child: Text(
                'Pass ',
                textAlign: TextAlign.end,
                style: TextStyle(fontSize: 13, color: AppTheme.textSub),
              ),
            ),
            Container(width: 2, height: 16, color: AppTheme.textSub),
            const Expanded(flex: 100 - Quiz.passPercent, child: SizedBox()),
          ],
        ),
      ],
    );
  }
}
