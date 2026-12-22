import 'package:flutter/material.dart';

import '../theme/theme.dart';

class AppButton extends StatelessWidget {
  const AppButton(this.label, {super.key, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
        ),
        onPressed: onTap,
        child: Text(label),
      ),
    );
  }
}
