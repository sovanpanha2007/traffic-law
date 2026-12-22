import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'answer_option_tile.dart';
import 'asset_image_box.dart';

// An answer option shown as a picture (for example a road sign).
// The option text is not shown: the image is the answer.
class ImageAnswerTile extends StatelessWidget {
  const ImageAnswerTile({
    super.key,
    required this.number,
    required this.imagePath,
    required this.state,
    required this.onTap,
  });

  final int number;
  final String imagePath;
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

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Row(children: [Text('$number'), const Spacer(), icon]),
            Expanded(child: AssetImageBox(path: imagePath, height: 100)),
          ],
        ),
      ),
    );
  }
}
