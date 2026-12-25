import 'package:flutter/material.dart';

import '../theme/theme.dart';

class ScoreCircle extends StatelessWidget {
  const ScoreCircle({super.key, required this.correct, required this.total});

  final int correct;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(80), // half the size = a circle
        border: Border.all(color: AppTheme.primary, width: 6),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Total Score',
            style: TextStyle(fontSize: 14, color: AppTheme.textSub),
          ),
          const SizedBox(height: 4),
          Text(
            '$correct / $total',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
