import 'package:flutter/material.dart';

import '../theme/theme.dart';

// A bar in three parts: right answers blue, wrong ones red, undone ones grey.
class AnswerBar extends StatelessWidget {
  const AnswerBar({
    super.key,
    required this.correct,
    required this.wrong,
    required this.undone,
  });

  final int correct;
  final int wrong;
  final int undone; // questions of the quizzes not taken yet

  @override
  Widget build(BuildContext context) {
    if (correct + wrong + undone == 0) {
      return Container(height: 8, color: AppTheme.line);
    }
    return Row(
      children: [
        if (correct > 0)
          Expanded(
            flex: correct,
            child: Container(height: 8, color: AppTheme.primaryLight),
          ),
        if (wrong > 0)
          Expanded(
            flex: wrong,
            child: Container(height: 8, color: AppTheme.wrong),
          ),
        if (undone > 0)
          Expanded(
            flex: undone,
            child: Container(height: 8, color: AppTheme.line),
          ),
      ],
    );
  }
}
