import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'badge_image.dart';

// One badge card: picture, quiz title, and the score that earned it.
class BadgeTile extends StatelessWidget {
  const BadgeTile({
    super.key,
    required this.title,
    required this.score,
    required this.onTap,
  });

  final String title;
  final String? score; // null while the badge is locked
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final earned = score != null;
    return Material(
      color: earned ? AppTheme.background : AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: earned ? AppTheme.primary : AppTheme.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Column(
            children: [
              BadgeImage(size: 56, earned: earned),
              const SizedBox(height: 8),
              Text(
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
              const SizedBox(height: 4),
              Text(
                score ?? 'Locked',
                style: const TextStyle(fontSize: 13, color: AppTheme.textSub),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
