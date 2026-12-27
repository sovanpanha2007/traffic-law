import 'package:flutter/material.dart';

import '../../model/achievement/certificate.dart';
import '../theme/theme.dart';

// The certificate with its double frame. While locked it is a grey preview
// that says what is left to do.
class CertificateCard extends StatelessWidget {
  const CertificateCard({
    super.key,
    required this.certificate,
    required this.quizzesLeft,
  });

  final Certificate? certificate;
  final int quizzesLeft; // quizzes to pass before the final exam

  String get howToEarn {
    if (quizzesLeft == 0) return 'Pass the final exam to get it.';
    final quizzes = quizzesLeft == 1 ? 'quiz' : 'quizzes';
    return 'Pass $quizzesLeft more $quizzes, then the final exam.';
  }

  @override
  Widget build(BuildContext context) {
    final earned = certificate;
    final color = earned == null ? AppTheme.textSub : AppTheme.primary;
    final frame = earned == null ? AppTheme.line : AppTheme.primary;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: earned == null ? AppTheme.surface : AppTheme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: frame, width: 2),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: frame),
        ),
        child: Column(
          children: [
            Icon(
              earned == null ? Icons.lock_outline : Icons.workspace_premium,
              size: 32,
              color: color,
            ),
            const SizedBox(height: 4),
            Text(
              Certificate.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              earned == null ? 'Your name' : earned.holderName,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, color: color),
            ),
            // the line under the name
            Container(
              width: 200,
              height: 1,
              margin: const EdgeInsets.only(top: 4, bottom: 12),
              color: color,
            ),
            if (earned != null) ...[
              Text(
                '${earned.issuedAt.day}/${earned.issuedAt.month}/${earned.issuedAt.year}',
                style: TextStyle(fontSize: 16, color: color),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              earned == null ? howToEarn : Certificate.description,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppTheme.textSub),
            ),
          ],
        ),
      ),
    );
  }
}
