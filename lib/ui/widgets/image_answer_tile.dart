import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'answer_option_tile.dart';
import 'asset_image_box.dart';

// An answer option shown as a picture (for example a road sign).
// The option text is not shown: the image is the answer.
class ImageAnswerTile extends StatelessWidget {
  const ImageAnswerTile({
    super.key,
    required this.imagePath,
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String imagePath;
  final String label; // for screen readers, never the answer itself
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

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppTheme.background,
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Align(alignment: Alignment.centerRight, child: icon),
            Semantics(
              label: label,
              child: AssetImageBox(path: imagePath),
            ),
            const SizedBox(height: 24), // keeps the picture in the middle
          ],
        ),
      ),
    );
  }
}
