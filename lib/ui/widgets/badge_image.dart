import 'package:flutter/material.dart';

import '../theme/theme.dart';

// Placeholder X for every badge until the real pictures are ready.
// Grey, because a red X means a wrong answer.
class BadgeImage extends StatelessWidget {
  const BadgeImage({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.line, width: 2),
      ),
      child: Icon(Icons.close, size: size / 2, color: AppTheme.textSub),
    );
  }
}
