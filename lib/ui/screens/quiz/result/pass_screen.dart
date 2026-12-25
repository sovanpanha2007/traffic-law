import 'package:flutter/material.dart';

import '../../../theme/theme.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/badge_image.dart';
import '../../../widgets/score_circle.dart';

class PassScreen extends StatelessWidget {
  const PassScreen({
    super.key,
    required this.correct,
    required this.total,
    required this.onReceiveBadge,
  });

  final int correct;
  final int total;
  final VoidCallback onReceiveBadge;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const BadgeImage(size: 120),
              const SizedBox(height: 8),
              const Text(
                'Traffic Law Badge',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'You passed!',
                style: TextStyle(fontSize: 18, color: AppTheme.correct),
              ),
              const SizedBox(height: 24),
              ScoreCircle(correct: correct, total: total),
              const SizedBox(height: 32),
              AppButton(
                'Receive badge',
                onTap: () {
                  onReceiveBadge();
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
