import 'package:flutter/material.dart';

import '../theme/theme.dart';

// A bar filled as far as the share of right answers.
class AnswerBar extends StatelessWidget {
  const AnswerBar({super.key, required this.correct, required this.total});

  final int correct;
  final int total;

  @override
  Widget build(BuildContext context) {
    final wrong = total - correct;
    if (total == 0) {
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
            child: Container(height: 8, color: AppTheme.line),
          ),
      ],
    );
  }
}
