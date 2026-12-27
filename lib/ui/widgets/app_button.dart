import 'package:flutter/material.dart';

import '../theme/theme.dart';

class AppButton extends StatelessWidget {
  const AppButton(
    this.label, {
    super.key,
    required this.onTap,
    this.outlined = false,
  });

  final String label;
  final VoidCallback? onTap; // null = grey, not tappable
  final bool outlined; // true = secondary button: white with a border

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(40),
    );
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: outlined
          ? OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primary,
                side: BorderSide(
                  color: onTap == null ? AppTheme.line : AppTheme.primary,
                ),
                shape: shape,
              ),
              onPressed: onTap,
              child: Text(label),
            )
          : ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: shape,
              ),
              onPressed: onTap,
              child: Text(label),
            ),
    );
  }
}
