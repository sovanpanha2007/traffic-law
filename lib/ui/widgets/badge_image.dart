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
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size / 14),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: earned ? AppTheme.primary : AppTheme.line,
      ),
      // the thin ring inside the edge, like on a round road sign
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppTheme.background, width: size / 28),
        ),
        child: Icon(
          earned ? Icons.close : Icons.lock_outline,
          size: earned ? size / 2 : size / 2.6,
          color: earned ? AppTheme.background : AppTheme.textSub,
        ),
      ),
    );
  }
}
