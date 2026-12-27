import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'section_heading.dart';

// The name of a topic on a line, at the start of its part of the roadmap.
class TopicDivider extends StatelessWidget {
  const TopicDivider(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    // Solid, so the points scroll away behind it.
    return ColoredBox(
      color: AppTheme.background,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              color: AppTheme.background,
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Semantics(
                header: true,
                child: DefaultTextStyle.merge(
                  textAlign: TextAlign.center,
                  child: SectionHeading(title),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
