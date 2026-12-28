import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';

import '../../../model/learning/learning_point.dart';
import '../../../model/learning/learning_progress.dart';
import '../../../model/learning/lesson_card.dart';
import '../../../service/user_progress_service.dart';
import '../../theme/theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/lesson_card_view.dart';

// Shows every card of a lesson, the tapped one first.
// Swipe left or tap Know = known; swipe right or tap Don't know = back of the stack.
// Saving is the caller's job: onChanged reports the progress once no card is left.
class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.point,
    this.progress = const [],
    this.startCardId,
    this.onChanged,
  });

  final LessonPoint point;
  final List<LearningProgress> progress;
  final String? startCardId;
  final void Function(List<LearningProgress> progress)? onChanged;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final _service = UserProgressService();
  late List<String> _stack = _service.startLessonRound(
    widget.point,
    startCardId: widget.startCardId,
  );
  final _swiper = CardSwiperController();
  // True while a tapped card leaves: the package would let a second tap change the answer.
  bool _leaving = false;

  static const _maxTint = 0.2;

  @override
  void dispose() {
    _swiper.dispose();
    super.dispose();
  }

  LessonCard _card(String id) =>
      widget.point.cards.firstWhere((c) => c.id == id);

  // Green = known (left), red = don't know (right); strongest where letting go counts.
  Color _cardColor(int dragPercent) {
    final isKnown = dragPercent < 0;
    final sideColor = isKnown ? AppTheme.correct : AppTheme.wrong;
    // opacity: 0 = no, 1 = full colour
    final strength = min(dragPercent.abs() / 100, 1.0);
    return Color.lerp(AppTheme.surface, sideColor, strength * _maxTint)!;
  }

  void _tapSwipe(CardSwiperDirection direction) {
    if (_leaving) return;
    setState(() => _leaving = true);
    _swiper.swipe(direction);
  }

  // Returns false so the swiper stays on index 0: _stack decides which card is first.
  bool _onSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) {
    _onSwiped(direction == CardSwiperDirection.left);
    return false;
  }

  void _onSwiped(bool isKnown) {
    setState(() {
      _stack = isKnown
          ? _service.swipeKnow(_stack)
          : _service.swipeDontKnow(_stack);
      _leaving = false;
    });
    if (_stack.isEmpty) {
      widget.onChanged?.call(
        _service.completeLesson(
          widget.progress,
          widget.point,
          _stack,
          DateTime.now(),
        ),
      );
    }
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
                known: widget.point.cards.length - _stack.length,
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
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: 360,
                          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
                        ),
                        child: CardSwiper(
                          controller: _swiper,
                          cardsCount: _stack.length,
                          numberOfCardsDisplayed: min(2, _stack.length),
                          allowedSwipeDirection:
                              const AllowedSwipeDirection.symmetric(
                                horizontal: true,
                              ),
                          isDisabled: _leaving,
                          threshold: 80,
                          scale: 0.95,
                          padding: EdgeInsets.zero,
                          backCardOffset: Offset.zero,
                          onSwipe: _onSwipe,
                          cardBuilder: (context, index, dragPercent, _) =>
                              LessonCardView(
                                key: ValueKey(_stack[index]),
                                card: _card(_stack[index]),
                                color: _cardColor(dragPercent),
                              ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              'Know',
                              onTap: () => _tapSwipe(CardSwiperDirection.left),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppButton(
                              "Don't know",
                              outlined: true,
                              onTap: () => _tapSwipe(CardSwiperDirection.right),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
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
