import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'badge_image.dart';

// One badge in the grid: its picture, or a lock, with the title below.
class BadgeTile extends StatelessWidget {
  const BadgeTile({
    super.key,
    required this.title,
    required this.earned,
    required this.onTap,
  });

  final String title;
  final bool earned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: earned ? 'Earned' : 'Locked',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              BadgeImage(size: 72, earned: earned),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: earned ? FontWeight.w500 : FontWeight.normal,
                  color: earned ? AppTheme.textMain : AppTheme.textSub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
