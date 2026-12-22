import 'package:flutter/material.dart';

import '../../../theme/theme.dart';

class QuizDashboardScreen extends StatelessWidget {
  const QuizDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        title: const Text('Quiz', style: TextStyle(color: Colors.white)),
      ),
      body: const Center(child: Text('No results yet')),
    );
  }
}
