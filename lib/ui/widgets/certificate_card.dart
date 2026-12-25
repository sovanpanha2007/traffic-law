import 'package:flutter/material.dart';

import '../../model/achievement/certificate.dart';
import '../theme/theme.dart';

// The certificate, or how to get it while there is none.
class CertificateCard extends StatelessWidget {
  const CertificateCard({super.key, required this.certificate});

  final Certificate? certificate;

  @override
  Widget build(BuildContext context) {
    final earned = certificate;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: earned == null ? AppTheme.surface : AppTheme.background,
        borderRadius: BorderRadius.circular(12),
        border: earned == null
            ? null
            : Border.all(color: AppTheme.primary, width: 2),
      ),
      child: Column(
        children: [
          Icon(
            earned == null
                ? Icons.lock_outline
                : Icons.workspace_premium_outlined,
            size: 32,
            color: earned == null ? AppTheme.textSub : AppTheme.primary,
          ),
          const SizedBox(height: 8),
          const Text(
            Certificate.title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          if (earned == null)
            const Text(
              'Pass every quiz, then the final exam.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppTheme.textSub),
            )
          else ...[
            Text(
              earned.holderName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              Certificate.description,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppTheme.textSub),
            ),
          ],
        ],
      ),
    );
  }
}
