import 'package:flutter/material.dart';

import '../../../../model/quiz/quiz.dart';
import '../../../theme/theme.dart';

class QuizDashboardScreen extends StatelessWidget {
  const QuizDashboardScreen({super.key, required this.quiz});

  final Quiz quiz;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Traffic Law Quiz'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Attempts: ${quiz.attempts.length}'),
            const SizedBox(height: 16),
            const Expanded(child: Center(child: Text('No results yet'))),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {},
                child: const Text('Attempt Quiz'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
