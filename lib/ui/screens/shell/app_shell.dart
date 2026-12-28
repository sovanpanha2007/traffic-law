import 'package:flutter/material.dart';
import 'package:traffic_law/ui/screens/dashboard/dashbaord.dart';

import '../../../data/attempt_store.dart';
import '../../../data/certificate_store.dart';
import '../../../data/progress_store.dart';
import '../../../model/achievement/certificate.dart';
import '../../../model/learning/learning_point.dart';
import '../../../model/learning/learning_progress.dart';
import '../../../model/learning/learning_topic.dart';
import '../../../model/quiz/quiz_attempt.dart';
import '../../../service/user_achievement_service.dart';
import '../../../service/user_progress_service.dart';
import '../../theme/theme.dart';
import '../badges/badges_screen.dart';
import '../roadmap/roadmap_screen.dart';

// The frame of the app: the open tab, and the bottom bar to switch tabs.
// Keeps the learner's progress, quiz attempts and certificate, and saves them
// on the phone.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.loadTopics,
    required this.progressStore,
    required this.attemptStore,
    required this.certificateStore,
    this.progress = const [],
    this.attempts = const {},
    this.certificate,
  });

  final Future<List<LearningTopic>> Function() loadTopics;
  final ProgressStore progressStore;
  final AttemptStore attemptStore;
  final CertificateStore certificateStore;
  final List<LearningProgress> progress; // where the learner starts
  final Map<String, List<QuizAttempt>> attempts; // by quiz id
  final Certificate? certificate; // null = not earned yet

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  late List<LearningProgress> _progress = widget.progress;
  late Map<String, List<QuizAttempt>> _attempts = widget.attempts;
  late Certificate? _certificate = widget.certificate;
  List<LearningTopic>? _topics; // null until the roadmap has loaded them
  final _roadmap = GlobalKey<RoadmapScreenState>();

  // The roadmap loads the topics; the Badges tab uses the same ones.
  Future<List<LearningTopic>> _loadTopics() async {
    final topics = await widget.loadTopics();
    // if screen still open if so we update screen
    if (mounted) setState(() => _topics = topics);
    return topics;
  }

  Future<void> _onProgress(List<LearningProgress> progress) async {
    setState(() => _progress = progress);
    await _save(() => widget.progressStore.save(progress));
  }

  Future<void> _onAttempt(String quizId, QuizAttempt attempt) async {
    final attempts = {
      ..._attempts,
      quizId: [...?_attempts[quizId], attempt],
    };
    setState(() => _attempts = attempts);
    await _save(() => widget.attemptStore.save(attempts));
  }

  // Runs a save; if it fails, tells the learner instead of crashing (update with data)
  Future<void> _save(Future<void> Function() save) async {
    try {
      await save();
    } catch (error, stackTrace) {
      // The next save writes everything again.
      debugPrint('Could not save the progress: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your progress.')),
      );
    }
  }

  // no save : A failed save goes on to the certificate page, which offers Try again
  Future<void> _onCertificate(Certificate certificate) {
    setState(() => _certificate = certificate);
    return widget.certificateStore.save(certificate);
  }

  void _showOnRoadmap(LearningPoint point) {
    setState(() => _tab = 0);
    _roadmap.currentState?.travelTo(point);
  }

  void _showFinalOnRoadmap() {
    setState(() => _tab = 0);
    _roadmap.currentState?.travelToFinal();
  }

  Widget _badgesTab() {
    final topics = _topics;
    if (topics == null) {
      return const Center(child: Text('Open Home to load your badges.'));
    }
    final points = UserProgressService().quizPoints(topics, _attempts);
    return BadgesScreen(
      points: points,
      badges: UserAchievementService().badgesOf(points, _progress),
      certificate: _certificate,
      canOpenQuiz: (point) =>
          UserProgressService().isAvailable(topics, point, _progress),
      onShowPoint: _showOnRoadmap,
    );
  }

  Widget _dashboardTab() {
    final topics = _topics;
    if (topics == null) {
      return const Center(child: Text('Open Home to load your dashboard.'));
    }
    return DashBoard(
      topics: topics,
      progress: _progress,
      attempts: _attempts,
      certificate: _certificate,
      onShowPoint: _showOnRoadmap,
      onShowFinal: _showFinalOnRoadmap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      // Keeps every tab alive, so the roadmap stays where it was scrolled to.
      body: IndexedStack(
        index: _tab,
        children: [
          RoadmapScreen(
            key: _roadmap,
            loadTopics: _loadTopics,
            progress: _progress,
            onChanged: _onProgress,
            attempts: _attempts,
            onAttempt: _onAttempt,
            certificate: _certificate,
            onCertificate: _onCertificate,
          ),
          _badgesTab(),
          _dashboardTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.surface,
        indicatorColor: AppTheme.primaryLight,
        selectedIndex: _tab,
        onDestinationSelected: (tab) => setState(() => _tab = tab),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: Colors.white),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events, color: Colors.white),
            label: 'Badges',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart, color: Colors.white),
            label: 'Dashboard',
          ),
        ],
      ),
    );
  }
}
