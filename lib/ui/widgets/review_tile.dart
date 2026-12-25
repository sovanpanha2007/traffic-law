import 'package:flutter/material.dart';

import '../theme/theme.dart';

// One wrong question in the dashboard list. Reviewed ones are grey with a check.
class ReviewTile extends StatelessWidget {
  const ReviewTile({
    super.key,
    required this.text,
    required this.reviewed,
    required this.onTap,
  });

  final String text;
  final bool reviewed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: 64,
      shape: const Border(bottom: BorderSide(color: AppTheme.line)),
      leading: reviewed
          ? const Icon(Icons.check, color: AppTheme.correct)
          : null,
      title: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          color: reviewed ? AppTheme.textSub : AppTheme.textMain,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.textSub),
      onTap: onTap,
    );
  }
}
