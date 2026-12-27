import 'dart:math';

import 'package:flutter/material.dart';

import '../../../model/learning/learning_point.dart';
import '../../../model/learning/learning_progress.dart';
import '../../../model/learning/learning_topic.dart';
import '../../../service/user_progress_service.dart';
import '../../theme/theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/roadmap_point_circle.dart';
import '../../widgets/topic_divider.dart';
import '../lesson/lesson_overview_screen.dart';
import '../quiz/dashboard/quiz_dashboard_screen.dart';

// Home: every topic with its lessons and quizzes, the final certificate last.
// onChanged passes on the progress that the lesson and quiz screens report.
class RoadmapScreen extends StatefulWidget {
  const RoadmapScreen({
    super.key,
    required this.loadTopics,
    this.progress = const [],
    this.onChanged,
  });

  final Future<List<LearningTopic>> Function() loadTopics;
  final List<LearningProgress> progress;
  final void Function(List<LearningProgress> progress)? onChanged;

  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  late Future<List<LearningTopic>> _topics = _load();

  Future<List<LearningTopic>> _load() async {
    try {
      return await widget.loadTopics();
    } catch (error, stackTrace) {
      debugPrint('Could not load the topics: $error\n$stackTrace');
      rethrow;
    }
  }

  void _retry() {
    setState(() {
      _topics = _load();
    });
  }

  void _openPoint(LearningPoint point) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => _screenOf(point)),
    );
  }

  Widget _screenOf(LearningPoint point) {
    return switch (point) {
      LessonPoint() => LessonOverviewScreen(
        point: point,
        progress: widget.progress,
        onChanged: widget.onChanged,
      ),
      QuizPoint() => QuizDashboardScreen(
        quiz: point.quiz,
        point: point,
        progress: widget.progress,
        onChanged: widget.onChanged,
      ),
      _ => throw ArgumentError('No screen for point ${point.id}'),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: FutureBuilder<List<LearningTopic>>(
          future: _topics,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final topics = snapshot.data;
            if (topics == null) return _LoadError(onRetry: _retry);
            return _Roadmap(
              topics: topics,
              progress: widget.progress,
              onOpen: _openPoint,
            );
          },
        ),
      ),
    );
  }
}

class _Roadmap extends StatelessWidget {
  const _Roadmap({
    required this.topics,
    required this.progress,
    required this.onOpen,
  });

  final List<LearningTopic> topics;
  final List<LearningProgress> progress;
  final ValueChanged<LearningPoint> onOpen;

  @override
  Widget build(BuildContext context) {
    final isFinalOpen = UserProgressService().isFinalAvailable(
      topics,
      progress,
    );
    return CustomScrollView(
      slivers: [
        const SliverPadding(
          padding: EdgeInsets.all(16),
          sliver: SliverToBoxAdapter(
            child: Text(
              'Traffic Law KH',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppTheme.primary,
              ),
            ),
          ),
        ),
        for (final topic in topics)
          // The name stays at the top until the next topic pushes it away.
          SliverMainAxisGroup(
            slivers: [
              PinnedHeaderSliver(child: TopicDivider(topic.title)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverList.separated(
                  itemCount: topic.points.length,
                  separatorBuilder: (_, i) => _pathArrow(i),
                  itemBuilder: (_, i) => _pathPoint(topic.points[i], i),
                ),
              ),
            ],
          ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: RoadmapPointCircle(
                icon: Icons.workspace_premium_outlined,
                title: 'Final certificate',
                state: isFinalOpen ? PointState.open : PointState.locked,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // The path goes left, middle, right, middle, and again.
  static const _turns = [-0.8, 0.0, 0.8, 0.0];

  double _turn(int index) => _turns[index % _turns.length];

  // Keeps the path narrow on a wide screen.
  Widget _onPath(Widget child) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: child,
      ),
    );
  }

  Widget _pathPoint(LearningPoint point, int index) {
    final state = _stateOf(point);
    return _onPath(
      Align(
        alignment: Alignment(_turn(index), 0),
        child: RoadmapPointCircle(
          icon: _iconOf(point),
          title: point.title,
          state: state,
          type: point is QuizPoint ? 'Quiz' : 'Lesson',
          onTap: state == PointState.locked ? null : () => onOpen(point),
        ),
      ),
    );
  }

  // From the point at [index] to the next one.
  Widget _pathArrow(int index) {
    return _onPath(
      CustomPaint(
        size: const Size(double.infinity, 40),
        painter: _ArrowPainter(from: _turn(index), to: _turn(index + 1)),
      ),
    );
  }

  PointState _stateOf(LearningPoint point) {
    final service = UserProgressService();
    if (service.isPointCompleted(point.id, progress)) return PointState.done;
    return service.isAvailable(topics, point, progress)
        ? PointState.open
        : PointState.locked;
  }

  IconData _iconOf(LearningPoint point) {
    if (point is QuizPoint) return Icons.quiz_outlined;
    if (point is LessonPoint && point.isSignLesson) {
      return Icons.traffic_outlined;
    }
    return Icons.menu_book_outlined;
  }
}

// Draws an arrow down from one turn of the path to the next.
class _ArrowPainter extends CustomPainter {
  const _ArrowPainter({required this.from, required this.to});

  static const _gap = 4.0;
  static const _headLength = 10.0;

  final double from;
  final double to;

  @override
  void paint(Canvas canvas, Size size) {
    // The middle of a circle, placed the same way as Align places it.
    double x(double turn) =>
        size.width / 2 + turn * (size.width - RoadmapPointCircle.width) / 2;

    final start = Offset(x(from), _gap);
    final end = Offset(x(to), size.height - _gap);
    final paint = Paint()
      ..color = AppTheme.textSub
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(start, end, paint);
    final direction = (end - start).direction;
    for (final side in [-pi / 6, pi / 6]) {
      canvas.drawLine(
        end,
        end - Offset.fromDirection(direction + side, _headLength),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => from != old.from || to != old.to;
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Could not load the lessons.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: AppTheme.textMain),
          ),
          const SizedBox(height: 16),
          AppButton('Try again', onTap: onRetry),
        ],
      ),
    );
  }
}
