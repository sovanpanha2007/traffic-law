import 'package:flutter/material.dart';

import '../../model/quiz/quiz.dart';
import '../theme/theme.dart';

// The latest score, and a bar with a mark at the pass score.
class ScoreSummary extends StatelessWidget {
  const ScoreSummary({super.key, required this.quiz, required this.correct});

  final Quiz quiz;
  final int correct;

  @override
  Widget build(BuildContext context) {
    final total = quiz.questions.length;
    final passed = correct >= quiz.passCount;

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
          passed
              ? 'Passed'
              : 'Not passed yet. You need ${quiz.passCount} to pass.',
          style: const TextStyle(fontSize: 16, color: AppTheme.textSub),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final passX = constraints.maxWidth * Quiz.passPercent / 100;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 16,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      LinearProgressIndicator(
                        value: correct / total,
                        minHeight: 8,
                        color: AppTheme.primary,
                        backgroundColor: AppTheme.line,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      Positioned(
                        left: passX - 2,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          width: 4,
                          decoration: BoxDecoration(
                            color: AppTheme.textSub,
                            border: Border.symmetric(
                              vertical: BorderSide(color: AppTheme.background),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(left: passX - 30),
                  child: const SizedBox(
                    width: 60,
                    child: Text(
                      'Pass',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppTheme.textSub),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
