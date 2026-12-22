import 'package:flutter/material.dart';

import '../theme/theme.dart';

enum AnswerState { normal, correct, wrong }

class AnswerOptionTile extends StatelessWidget {
  const AnswerOptionTile({
    super.key,
    required this.number,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final int number;
  final String text;
  final AnswerState state;
  final VoidCallback? onTap; // null = already answered, not tappable

  @override
  Widget build(BuildContext context) {
    Color backgroundColor = AppTheme.background;
    Color borderColor = AppTheme.textSub;
    Widget icon = const SizedBox();

    if (state == AnswerState.correct) {
      backgroundColor = AppTheme.correctBackground;
      borderColor = AppTheme.correct;
      icon = const Icon(Icons.check_circle, color: AppTheme.correct);
    } else if (state == AnswerState.wrong) {
      backgroundColor = AppTheme.wrongBackground;
      borderColor = AppTheme.wrong;
      icon = const Icon(Icons.cancel, color: AppTheme.wrong);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: backgroundColor,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Text('$number'),
              const SizedBox(width: 12),
              Expanded(child: Text(text)),
              icon,
            ],
          ),
        ),
      ),
    );
  }
}
