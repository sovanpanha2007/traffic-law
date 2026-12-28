import 'package:flutter/material.dart';

import '../../../model/achievement/certificate.dart';
import '../../../model/learning/learning_point.dart';
import '../../../model/learning/learning_progress.dart';
import '../../../model/learning/learning_topic.dart';
import '../../../model/quiz/quiz_attempt.dart';
import '../../../service/user_progress_service.dart';
import '../../theme/theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/roadmap_point_circle.dart';
import '../../widgets/topic_divider.dart';
import '../final_exam/final_exam_screen.dart';
import '../lesson/lesson_overview_screen.dart';
import '../quiz/dashboard/quiz_dashboard_screen.dart';

// Home: every topic with its lessons and quizzes, the final certificate last.
// onChanged passes on the progress that the lesson and quiz screens report,
// onAttempt every finished quiz attempt, onCertificate the certificate of the
// final exam.
class RoadmapScreen extends StatefulWidget {
  const RoadmapScreen({
    super.key,
    required this.loadTopics,
    this.progress = const [],
    this.onChanged,
    this.attempts = const {},
    this.onAttempt,
    this.certificate,
    this.onCertificate,
  });

  final Future<List<LearningTopic>> Function() loadTopics;
  final List<LearningProgress> progress;
  final void Function(List<LearningProgress> progress)? onChanged;
  final Map<String, List<QuizAttempt>> attempts; // by quiz id
  final void Function(String quizId, QuizAttempt attempt)? onAttempt;
  final Certificate? certificate; // null = not earned yet
  final Future<void> Function(Certificate certificate)? onCertificate;

  @override
  State<RoadmapScreen> createState() => RoadmapScreenState();
}

// Public, so the Badges and Dashboard tabs can show a point on the path (see
// AppShell).
class RoadmapScreenState extends State<RoadmapScreen> {
  late Future<List<LearningTopic>> _topics = _load();
  final _path = GlobalKey<_RoadmapState>();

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

  // Slides to a point, open or locked. The learner taps it to start.
  void travelTo(LearningPoint point) => _path.currentState?._travelTo(point.id);

  // Slides to the last circle: the final exam and its certificate.
  void travelToFinal() => _path.currentState?._travelTo(_RoadmapState._finalId);

  void _openPoint(List<LearningTopic> topics, LearningPoint point) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => _screenOf(topics, point)),
    );
  }

  void _openFinalExam(List<LearningTopic> topics) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => FinalExamScreen(
          topics: topics,
          certificate: widget.certificate,
          onCertificate: widget.onCertificate,
        ),
      ),
    );
  }

  Widget _screenOf(List<LearningTopic> topics, LearningPoint opened) {
    final point = opened is QuizPoint
        ? UserProgressService().pointWithAttempts(opened, widget.attempts)
        : opened;
    final lesson = point is QuizPoint
        ? UserProgressService().lessonBefore(topics, point)
        : null;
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
        onAttempt: (attempt) => widget.onAttempt?.call(point.quiz.id, attempt),
        onReviewLesson: lesson == null
            ? null
            : () => _openPoint(topics, lesson),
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
              key: _path,
              topics: topics,
              progress: widget.progress,
              hasCertificate: widget.certificate != null,
              onOpen: (point) => _openPoint(topics, point),
              onOpenFinal: () => _openFinalExam(topics),
            );
          },
        ),
      ),
    );
  }
}

class _Roadmap extends StatefulWidget {
  const _Roadmap({
    super.key,
    required this.topics,
    required this.progress,
    required this.hasCertificate,
    required this.onOpen,
    required this.onOpenFinal,
  });

  final List<LearningTopic> topics;
  final List<LearningProgress> progress;
  final bool hasCertificate;
  final ValueChanged<LearningPoint> onOpen;
  final VoidCallback onOpenFinal;

  @override
  State<_Roadmap> createState() => _RoadmapState();
}

class _RoadmapState extends State<_Roadmap> {
  static const _finalId = 'final-certificate';

  final _pointKeys = <String, GlobalKey>{}; // by point id
  bool _isNextOnScreen = true;

  @override
  void initState() {
    super.initState();
    // Only here, so the page does not move when the learner comes back to it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _travelToNext();
    });
  }

  @override
  void didUpdateWidget(_Roadmap oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkNextLater();
  }

  // What to do next: a point, then the final exam; null once that is passed.
  String? get _nextId {
    if (widget.hasCertificate) return null;
    final next = UserProgressService().nextAvailablePoint(
      widget.topics,
      widget.progress,
    );
    return next?.id ?? _finalId;
  }

  GlobalKey _keyOf(String id) => _pointKeys.putIfAbsent(id, GlobalKey.new);

  void _travelTo(String id) {
    final pointContext = _pointKeys[id]?.currentContext;
    if (pointContext == null) return;
    Scrollable.ensureVisible(
      pointContext,
      alignment: 0.5, // the middle of the screen
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
  }

  void _travelToNext() {
    final id = _nextId;
    if (id != null) _travelTo(id);
  }

  // Waits for the layout, so the place of the point is the new one.
  void _checkNextLater() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) _checkNext();
      })
      ..ensureVisualUpdate();
  }

  void _checkNext() {
    final page = context.findRenderObject();
    final point = _pointKeys[_nextId]?.currentContext?.findRenderObject();
    if (page is! RenderBox || point is! RenderBox) return;
    final middle = point.localToGlobal(
      point.size.center(Offset.zero),
      ancestor: page,
    );
    final isOnScreen = middle.dy >= 0 && middle.dy <= page.size.height;
    if (isOnScreen != _isNextOnScreen) {
      setState(() => _isNextOnScreen = isOnScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NotificationListener<Notification>(
          onNotification: (_) {
            _checkNextLater();
            return false;
          },
          child: _points(),
        ),
        if (_nextId != null && !_isNextOnScreen)
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton.extended(
              onPressed: _travelToNext,
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.my_location),
              label: const Text('Continue'),
            ),
          ),
      ],
    );
  }

  Widget _points() {
    final finalState = _finalState();
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            color: AppTheme.primary,
            padding: const EdgeInsets.all(16),
            child: const Text(
              'Traffic Law KH',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppTheme.surface,
              ),
            ),
          ),
        ),
        for (final topic in widget.topics)
          // The name stays at the top until the next topic pushes it away.
          SliverMainAxisGroup(
            slivers: [
              PinnedHeaderSliver(child: TopicDivider(topic.title)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                // Not a lazy list: only a built point can be travelled to.
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      for (final (i, point) in topic.points.indexed)
                        _pathPoint(point, i),
                    ],
                  ),
                ),
              ),
            ],
          ),
        SliverPadding(
          // Room below, so the Continue button does not cover the last circle.
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: RoadmapPointCircle(
                key: _keyOf(_finalId),
                color: AppTheme.primary,
                icon: Icons.workspace_premium_outlined,
                title: 'Final certificate',
                state: finalState,
                onTap: finalState == PointState.locked
                    ? null
                    : widget.onOpenFinal,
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
          key: _keyOf(point.id),
          icon: _iconOf(point),
          title: point.title,
          state: state,
          type: point is QuizPoint ? 'Quiz' : 'Lesson',
          onTap: state == PointState.locked ? null : () => widget.onOpen(point),
        ),
      ),
    );
  }

  // A certificate is kept, also when new quizzes are added later.
  PointState _finalState() {
    if (widget.hasCertificate) return PointState.done;
    return UserProgressService().isFinalAvailable(
          widget.topics,
          widget.progress,
        )
        ? PointState.open
        : PointState.locked;
  }

  PointState _stateOf(LearningPoint point) {
    final service = UserProgressService();
    if (service.isPointCompleted(point.id, widget.progress)) {
      return PointState.done;
    }
    return service.isAvailable(widget.topics, point, widget.progress)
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
