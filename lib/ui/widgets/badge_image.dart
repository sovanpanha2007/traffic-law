import 'package:flutter/material.dart';

import '../theme/theme.dart';

// The badge picture of a quiz: assets/badge/<quiz id>.png.
// A locked badge shows a grey lock. A quiz without a picture shows a trophy.
class BadgeImage extends StatelessWidget {
  const BadgeImage({
    super.key,
    required this.quizId,
    required this.size,
    this.earned = true,
  });

  final String quizId;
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

    return Image.asset(
      'assets/badge/$quizId.png',
      width: size,
      height: size,
      errorBuilder: (context, error, stackTrace) {
        return _RoundBadge(
          size: size,
          color: AppTheme.primary,
          icon: Icons.emoji_events,
          iconColor: Colors.white,
        );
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
