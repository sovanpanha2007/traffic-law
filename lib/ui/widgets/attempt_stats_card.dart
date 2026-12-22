import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'stat_row.dart';

class AttemptStatsCard extends StatelessWidget {
  const AttemptStatsCard({
    super.key,
    required this.percent,
    required this.exp,
    required this.correct,
    required this.wrong,
  });

  final int percent;
  final int exp;
  final int correct;
  final int wrong;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primary, width: 6),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$percent%',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
                const Text(
                  'Correct',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSub),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              children: [
                StatRow(label: 'XP earned', value: exp),
                StatRow(label: 'Correct answers', value: correct),
                StatRow(label: 'Wrong answers', value: wrong),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
