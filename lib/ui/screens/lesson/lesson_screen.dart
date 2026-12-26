import 'package:flutter/material.dart';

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
  // New key per swipe, so a lone card swiped right can be shown again.
  // The buttons also use it to swipe the front card.
  var _cardKey = GlobalKey<_SwipeCardState>();

  LessonCard _card(String id) =>
      widget.point.cards.firstWhere((c) => c.id == id);

  LessonCard get _front => _card(_stack.first);
  LessonCard get _next => _card(_stack[1]);

  void _onSwiped(bool isKnown) {
    setState(() {
      _stack = isKnown
          ? _service.swipeKnow(_stack)
          : _service.swipeDontKnow(_stack);
      _cardKey = GlobalKey();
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
                        child: _SwipeCard(
                          key: _cardKey,
                          onSwiped: _onSwiped,
                          behind: _stack.length > 1
                              ? LessonCardView(card: _next)
                              : null,
                          card: _front,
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
                              onTap: () => _cardKey.currentState?.swipe(true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppButton(
                              "Don't know",
                              outlined: true,
                              onTap: () => _cardKey.currentState?.swipe(false),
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

// The front card follows the finger, tilts and fades; the next card waits behind.
// Dragged past 40% of its width (or flung) it leaves, else it springs back.
class _SwipeCard extends StatefulWidget {
  const _SwipeCard({
    super.key,
    required this.card,
    required this.onSwiped,
    this.behind,
  });

  final LessonCard card;
  final Widget? behind;
  final void Function(bool isKnown) onSwiped;

  @override
  State<_SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<_SwipeCard>
    with SingleTickerProviderStateMixin {
  static const _leaveFraction = 0.4;
  static const _flingSpeed = 700.0;
  static const _maxTilt = 0.2;
  static const _maxTint = 0.35;

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  )..addListener(_step);
  double _dx = 0;
  double _from = 0;
  double _target = 0;
  bool _leaving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Green = known (left), red = don't know (right); strongest where letting go counts.
  Color _cardColor(double progress) {
    final target = _dx < 0 ? AppTheme.correct : AppTheme.wrong;
    final strength = (progress / _leaveFraction).clamp(0.0, 1.0);
    return Color.lerp(AppTheme.surface, target, strength * _maxTint)!;
  }

  void _step() => setState(() {
    _dx =
        _from + (_target - _from) * Curves.easeOut.transform(_controller.value);
  });

  // A new move replaces a running one, whose future then never completes.
  Future<void> _moveTo(double target) {
    _from = _dx;
    _target = target;
    return _controller.forward(from: 0);
  }

  // The card leaves to its side: left = known, right = don't know.
  Future<void> swipe(bool isKnown) async {
    if (_leaving) return;
    _leaving = true;
    await _moveTo((isKnown ? -1 : 1) * context.size!.width * 1.5);
    widget.onSwiped(isKnown);
  }

  Future<void> _onDragEnd(DragEndDetails details, double width) async {
    final speed = details.velocity.pixelsPerSecond.dx;
    final flung = speed.abs() > _flingSpeed && speed.sign == _dx.sign;
    if (_dx.abs() > width * _leaveFraction || flung) {
      await swipe(_dx < 0);
    } else {
      await _moveTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final progress = (_dx.abs() / width).clamp(0.0, 1.0);
        final behind = widget.behind;
        return Stack(
          children: [
            if (behind != null)
              Transform.scale(scale: 0.95 + 0.05 * progress, child: behind),
            GestureDetector(
              onHorizontalDragUpdate: (d) {
                if (!_controller.isAnimating) {
                  setState(() => _dx += d.delta.dx);
                }
              },
              onHorizontalDragEnd: (d) {
                if (!_controller.isAnimating) _onDragEnd(d, width);
              },
              child: Opacity(
                opacity: 1 - progress,
                child: Transform.translate(
                  offset: Offset(_dx, 0),
                  child: Transform.rotate(
                    angle: _dx / width * _maxTilt,
                    child: LessonCardView(
                      card: widget.card,
                      color: _cardColor(progress),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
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
