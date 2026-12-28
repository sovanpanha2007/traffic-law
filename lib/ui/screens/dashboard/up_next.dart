import 'package:flutter/material.dart';
import 'package:traffic_law/ui/theme/theme.dart';
import 'package:traffic_law/ui/widgets/app_button.dart';

// The card with the learner's next step and one button to open it.
class UpNext extends StatelessWidget {
  final String label; // what kind of step, e.g. "Lesson"
  final String title;
  final String button;
  final VoidCallback onTap;

  const UpNext({
    super.key,
    required this.label,
    required this.title,
    required this.button,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: AppTheme.textSub),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          AppButton(button, onTap: onTap),
        ],
      ),
    );
  }
}
