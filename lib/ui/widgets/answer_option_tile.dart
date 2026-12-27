import 'package:flutter/material.dart';

import '../theme/theme.dart';

// selected = picked in the final exam, without telling if it is right
enum AnswerState { normal, selected, correct, wrong }

class AnswerOptionTile extends StatelessWidget {
  const AnswerOptionTile({
    super.key,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String text;
  final AnswerState state;
  final VoidCallback? onTap; // null = already answered, not tappable

  @override
  Widget build(BuildContext context) {
    Color borderColor = AppTheme.textSub;
    // Same size as the icon, so nothing moves when the answer is revealed.
    Widget icon = const SizedBox(width: 24, height: 24);

    if (state == AnswerState.selected) {
      borderColor = AppTheme.primaryLight;
      icon = const Icon(
        Icons.radio_button_checked,
        color: AppTheme.primaryLight,
      );
    } else if (state == AnswerState.correct) {
      borderColor = AppTheme.correct;
      icon = const Icon(Icons.check_circle, color: AppTheme.correct);
    } else if (state == AnswerState.wrong) {
      borderColor = AppTheme.wrong;
      icon = const Icon(Icons.cancel, color: AppTheme.wrong);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.background,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(child: Text(text)),
              const SizedBox(width: 8),
              icon,
            ],
          ),
        ),
      ),
    );
  }
}
