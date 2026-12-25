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
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: earned ? AppTheme.background : AppTheme.surface,
        border: earned ? Border.all(color: AppTheme.primary, width: 2) : null,
      ),
      child: Icon(
        earned ? Icons.close : Icons.lock_outline,
        size: earned ? size / 2 : size / 3,
        color: earned ? AppTheme.primary : AppTheme.textSub,
      ),
    );
  }
}
