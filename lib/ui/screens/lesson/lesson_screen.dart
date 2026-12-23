import 'package:flutter/material.dart';

import '../../../model/learning/known_card.dart';
import '../../../model/learning/learning_point.dart';
import '../../../model/learning/learning_progress.dart';
import '../../../model/learning/lesson_card.dart';
import '../../../service/user_progress_service.dart';
import '../../theme/theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/lesson_card_view.dart';

// Shows the cards of a lesson not yet known, front card first.
// Swipe left = known, swipe right = back of the stack.
// Saving is the caller's job: onChanged reports the lists after each known card.
class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.point,
    required this.known,
    this.progress = const [],
    this.onChanged,
  });

  final LessonPoint point;
  final List<KnownCard> known;
  final List<LearningProgress> progress;
  final void Function(List<KnownCard> known, List<LearningProgress> progress)?
  onChanged;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final _service = UserProgressService();
  late List<KnownCard> _known = widget.known;
  late List<LearningProgress> _progress = widget.progress;
  late List<String> _stack = _service.startLessonRound(
    widget.point,
    widget.known,
  );
  // New key per swipe, so a lone card swiped left can be shown again.
  int _swipes = 0;

  LessonCard get _front =>
      widget.point.cards.firstWhere((c) => c.id == _stack.first);

  void _onSwiped(DismissDirection direction) {
    setState(() {
      if (direction == DismissDirection.endToStart) {
        final now = DateTime.now();
        _known = _service.markCardKnown(
          known: _known,
          point: widget.point,
          cardId: _stack.first,
          knownAt: now,
        );
        _progress = _service.completeLesson(
          _progress,
          widget.point,
          _known,
          now,
        );
        _stack = _service.swipeKnow(_stack);
        widget.onChanged?.call(_known, _progress);
      } else {
        _stack = _service.swipeDontKnow(_stack);
      }
      _swipes++;
    });
  }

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
                known: widget.point.knownCardCount(_known),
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
            : Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 360,
                    maxHeight: MediaQuery.sizeOf(context).height * 0.6,
                  ),
                  child: Dismissible(
                    key: ValueKey('$_swipes-${_front.id}'),
                    direction: DismissDirection.horizontal,
                    onDismissed: _onSwiped,
                    child: LessonCardView(card: _front),
                  ),
                ),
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
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        ' $known / $total',
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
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
