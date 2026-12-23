import 'package:flutter/material.dart';

import '../../../model/learning/known_card.dart';
import '../../../model/learning/learning_point.dart';
import '../../../model/learning/lesson_card.dart';
import '../../../service/user_progress_service.dart';
import '../../theme/theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/lesson_card_view.dart';

// Shows the cards of a lesson not yet known, front card first. Display only.
class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.point, required this.known});

  final LessonPoint point;
  final List<KnownCard> known;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final List<String> _stack = UserProgressService().startLessonRound(
    widget.point,
    widget.known,
  );

  LessonCard get _front =>
      widget.point.cards.firstWhere((c) => c.id == _stack.first);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: Text(widget.point.title),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: _KnownPill(
                known: widget.point.knownCardCount(widget.known),
                total: widget.point.cards.length,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _stack.isEmpty
            ? _AllKnown(onBack: () => Navigator.pop(context))
            : Column(
                children: [
                  Expanded(child: LessonCardView(card: _front)),
                  // Room for the swipe buttons (#24).
                  const SizedBox(height: 96),
                ],
              ),
      ),
    );
  }
}

class _KnownPill extends StatelessWidget {
  const _KnownPill({required this.known, required this.total});

  final int known;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.correctBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        'Known $known / $total',
        style: const TextStyle(
          fontSize: 14,
          color: AppTheme.correct,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _AllKnown extends StatelessWidget {
  const _AllKnown({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('All cards known', style: TextStyle(fontSize: 20)),
        const SizedBox(height: 24),
        AppButton('Back', onTap: onBack),
      ],
    );
  }
}
