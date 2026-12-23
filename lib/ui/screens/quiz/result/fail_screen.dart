import 'package:flutter/material.dart';

import '../../../theme/theme.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/score_circle.dart';

class FailScreen extends StatelessWidget {
  const FailScreen({super.key, required this.correct, required this.total});

  final int correct;
  final int total;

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
              ScoreCircle(correct: correct, total: total),
              const SizedBox(height: 24),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cancel, color: AppTheme.wrong),
                  SizedBox(width: 8),
                  Text(
                    'Failed',
                    style: TextStyle(fontSize: 20, color: AppTheme.wrong),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              AppButton('View board', onTap: () => Navigator.pop(context)),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Coming soon')),
                    );
                  },
                  child: const Text('Review content'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
