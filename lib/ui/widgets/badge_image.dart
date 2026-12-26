import 'package:flutter/material.dart';

import '../theme/theme.dart';

// The badge picture of a quiz (quiz.imagePath).
// A locked badge shows a grey lock. No path or a wrong path shows a trophy.
class BadgeImage extends StatelessWidget {
  const BadgeImage({
    super.key,
    required this.path,
    required this.size,
    this.earned = true,
  });

  final String? path;
  final double size;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    if (!earned) {
      return _RoundBadge(
        size: size,
        color: AppTheme.line,
        icon: Icons.lock_outline,
        iconColor: AppTheme.textSub,
      );
    }

    final trophy = _RoundBadge(
      size: size,
      color: AppTheme.primary,
      icon: Icons.emoji_events,
      iconColor: Colors.white,
    );
    final imagePath = path;
    if (imagePath == null) {
      return trophy;
    }

    return Image.asset(
      imagePath,
      width: size,
      height: size,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Image not found: $imagePath');
        return trophy;
      },
    );
  }
}

// Three circles on top of each other make the white ring.
class _RoundBadge extends StatelessWidget {
  const _RoundBadge({
    required this.size,
    required this.color,
    required this.icon,
    required this.iconColor,
  });

  final double size;
  final Color color;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size * 0.5,
      backgroundColor: color,
      child: CircleAvatar(
        radius: size * 0.43,
        backgroundColor: Colors.white,
        child: CircleAvatar(
          radius: size * 0.39,
          backgroundColor: color,
          child: Icon(icon, size: size * 0.4, color: iconColor),
        ),
      ),
    );
  }
}
