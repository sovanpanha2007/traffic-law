import 'package:flutter/material.dart';

import '../theme/theme.dart';

// One step on the roadmap: an icon in a circle, the title under it.
class RoadmapPointCircle extends StatelessWidget {
  const RoadmapPointCircle({
    super.key,
    required this.icon,
    required this.title,
    this.type,
  });

  static const double width = 140;
  static const double _size = 72;

  final IconData icon;
  final String title;
  final String? type; // read by screen readers, the icon shows it

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: SizedBox(
        width: width,
        child: Column(
          children: [
            Container(
              width: _size,
              height: _size,
              decoration: const BoxDecoration(
                color: AppTheme.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 32,
                color: Colors.white,
                semanticLabel: type,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppTheme.textMain),
            ),
          ],
        ),
      ),
    );
  }
}
