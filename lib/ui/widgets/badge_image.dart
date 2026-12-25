import 'package:flutter/material.dart';

import '../theme/theme.dart';

// Placeholder X for every badge until the real pictures are ready.
// Never red, because a red X means a wrong answer. A locked badge shows a lock.
class BadgeImage extends StatelessWidget {
  const BadgeImage({super.key, required this.size, this.earned = true});

  final double size;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    Color color = AppTheme.line;
    Widget icon = Icon(
      Icons.lock_outline,
      size: size * 0.4,
      color: AppTheme.textSub,
    );

    if (earned) {
      color = AppTheme.primary;
      icon = Icon(Icons.close, size: size * 0.5, color: Colors.white);
    }

    // Three circles on top of each other make the white ring.
    return CircleAvatar(
      radius: size * 0.5,
      backgroundColor: color,
      child: CircleAvatar(
        radius: size * 0.43,
        backgroundColor: Colors.white,
        child: CircleAvatar(
          radius: size * 0.39,
          backgroundColor: color,
          child: icon,
        ),
      ),
    );
  }
}
