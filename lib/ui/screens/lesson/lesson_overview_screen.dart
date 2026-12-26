import 'package:flutter/material.dart';

import '../../../model/learning/learning_point.dart';
import '../../../model/learning/learning_progress.dart';
import '../../../service/user_progress_service.dart';
import '../../theme/theme.dart';
import '../../widgets/lesson_card_tile.dart';
import '../../widgets/sign_card_tile.dart';
import 'lesson_screen.dart';

// Shows every card of a lesson: a picture grid for sign lessons, else a list.
// Tapping one starts swiping at that card.
// The top bar shows a check once the lesson is finished.
// Saving is the caller's job: onChanged passes on what LessonScreen reports.
class LessonOverviewScreen extends StatefulWidget {
  const LessonOverviewScreen({
    super.key,
    required this.point,
    this.progress = const [],
    this.onChanged,
  });

  final LessonPoint point;
  final List<LearningProgress> progress;
  final void Function(List<LearningProgress> progress)? onChanged;

  @override
  State<LessonOverviewScreen> createState() => _LessonOverviewScreenState();
}

class _LessonOverviewScreenState extends State<LessonOverviewScreen> {
  late List<LearningProgress> _progress = widget.progress;

  void _onChanged(List<LearningProgress> progress) {
    setState(() => _progress = progress);
    widget.onChanged?.call(progress);
  }

  void _openCard(String cardId) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => LessonScreen(
          point: widget.point,
          progress: _progress,
          startCardId: cardId,
          onChanged: _onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = widget.point.cards;
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: Text(widget.point.title),
        actions: [
          if (UserProgressService().isPointCompleted(
            widget.point.id,
            _progress,
          ))
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Icon(Icons.check_circle, semanticLabel: 'Lesson finished'),
            ),
        ],
      ),
      body: cards.isEmpty
          ? const Center(child: Text('No cards yet'))
          : widget.point.isSignLesson
          ? GridView.count(
              padding: const EdgeInsets.all(16),
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                for (final card in cards)
                  SignCardTile(card: card, onTap: () => _openCard(card.id)),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: cards.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => LessonCardTile(
                card: cards[i],
                onTap: () => _openCard(cards[i].id),
              ),
            ),
    );
  }
}
