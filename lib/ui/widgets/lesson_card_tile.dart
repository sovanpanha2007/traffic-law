import 'package:flutter/material.dart';

import '../../model/learning/lesson_card.dart';
import '../theme/theme.dart';

// One card in the lesson overview: title and a short preview.
class LessonCardTile extends StatelessWidget {
  const LessonCardTile({super.key, required this.card, required this.onTap});

  final LessonCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        title: Text(
          card.title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppTheme.textMain,
          ),
        ),
        subtitle: Text(
          card.body,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, color: AppTheme.textSub),
        ),
        onTap: onTap,
      ),
    );
  }
}
