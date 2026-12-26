import 'package:flutter/material.dart';

import '../../model/learning/lesson_card.dart';
import '../theme/theme.dart';
import 'asset_image_box.dart';

// One sign in the lesson overview: picture only, the title is for screen readers.
class SignCardTile extends StatelessWidget {
  const SignCardTile({super.key, required this.card, required this.onTap});

  final LessonCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: card.title,
      button: true,
      child: Material(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: AssetImageBox(path: card.imagePath!),
          ),
        ),
      ),
    );
  }
}
