import 'package:flutter/material.dart';

import '../theme/theme.dart';

// One step on the roadmap: icon, title and what kind of step it is.
class RoadmapPointTile extends StatelessWidget {
  const RoadmapPointTile({
    super.key,
    required this.icon,
    required this.title,
    this.label,
  });

  final IconData icon;
  final String title;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        minTileHeight: 64,
        leading: Icon(icon, color: AppTheme.primary),
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, color: AppTheme.textMain),
        ),
        subtitle: label == null
            ? null
            : Text(
                label,
                style: const TextStyle(fontSize: 14, color: AppTheme.textSub),
              ),
      ),
    );
  }
}
