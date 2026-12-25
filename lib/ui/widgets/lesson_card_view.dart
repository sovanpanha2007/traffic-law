import 'package:flutter/material.dart';

import '../../model/learning/lesson_card.dart';
import '../theme/theme.dart';
import 'asset_image_box.dart';

// One lesson card: article, title, optional image, and a body that scrolls when long.
class LessonCardView extends StatelessWidget {
  const LessonCardView({
    super.key,
    required this.card,
    this.color = AppTheme.surface,
  });

  final LessonCard card;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final imagePath = card.imagePath;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                card.article,
                style: const TextStyle(fontSize: 14, color: AppTheme.textSub),
              ),
              const SizedBox(height: 8),
              if (imagePath != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Center(
                    child: AssetImageBox(path: imagePath, height: 160),
                  ),
                ),
              Text(
                card.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textMain,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                card.body,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: AppTheme.textMain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
