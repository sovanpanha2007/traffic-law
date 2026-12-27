import 'package:flutter/material.dart';

import '../theme/theme.dart';

enum PointState { done, open, locked }

// One step on the roadmap: an icon in a circle, the title under it.
// Done and locked also have a small mark, so color is never the only sign.
class RoadmapPointCircle extends StatelessWidget {
  const RoadmapPointCircle({
    super.key,
    required this.icon,
    required this.title,
    required this.state,
    this.type,
    this.color,
    this.onTap,
  });

  static const double width = 140;
  static const double _size = 72;

  final IconData icon;
  final String title;
  final PointState state;
  final String? type; // read by screen readers, the icon shows it
  final Color? color; // null = the color of the state
  final VoidCallback? onTap;

  Color get _color => switch (state) {
    PointState.done => AppTheme.correct,
    PointState.open => AppTheme.primary,
    PointState.locked => AppTheme.line,
  };

  @override
  Widget build(BuildContext context) {
    final isLocked = state == PointState.locked;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: SizedBox(
          width: width,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Column(
              children: [
                Stack(
                  children: [
                    Container(
                      width: _size,
                      height: _size,
                      decoration: BoxDecoration(
                        color: color ?? _color,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 32,
                        color: isLocked && color == null
                            ? AppTheme.textSub
                            : Colors.white,
                        semanticLabel: [?type, state.name].join(', '),
                      ),
                    ),
                    if (state == PointState.done)
                      const _Mark(Icons.check, color: AppTheme.correct),
                    if (isLocked)
                      const _Mark(Icons.lock, color: AppTheme.textSub),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isLocked ? AppTheme.textSub : AppTheme.textMain,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// The small check or lock on the corner of the circle.
class _Mark extends StatelessWidget {
  const _Mark(this.icon, {required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppTheme.background,
          shape: BoxShape.circle,
          border: Border.all(color: color),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}
