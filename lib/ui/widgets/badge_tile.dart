import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'badge_image.dart';

// One badge card: picture, quiz title, and the score that earned it.
class BadgeTile extends StatelessWidget {
  const BadgeTile({
    super.key,
    required this.imagePath,
    required this.title,
    required this.score,
    required this.onTap,
  });

  final String? imagePath; // the badge picture
  final String title;
  final String? score; // null while the badge is locked
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final earned = score != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        decoration: BoxDecoration(
          color: earned ? AppTheme.background : AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: earned ? AppTheme.primary : AppTheme.line),
        ),
        child: Column(
          children: [
            BadgeImage(path: imagePath, size: 56, earned: earned),
            const SizedBox(height: 8),
            // Room for 2 lines, so every card has the same height.
            SizedBox(
              height: 36,
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  color: earned ? AppTheme.textMain : AppTheme.textSub,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              score ?? 'Locked',
              style: const TextStyle(fontSize: 13, color: AppTheme.textSub),
            ),
          ],
        ),
      ),
    );
  }
}
