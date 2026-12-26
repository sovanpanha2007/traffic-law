import 'package:flutter/material.dart';

import '../../../model/learning/learning_point.dart';
import '../../../model/learning/learning_topic.dart';
import '../../theme/theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/roadmap_point_tile.dart';
import '../../widgets/section_heading.dart';

// Home: every topic with its lessons and quizzes, the final certificate last.
class RoadmapScreen extends StatefulWidget {
  const RoadmapScreen({super.key, required this.loadTopics});

  final Future<List<LearningTopic>> Function() loadTopics;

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
            return _Roadmap(topics: topics);
          },
        ),
      ),
    );
  }
}

class _Roadmap extends StatelessWidget {
  const _Roadmap({required this.topics});

  final List<LearningTopic> topics;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Traffic Law KH',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppTheme.primary,
          ),
        ),
        for (final topic in topics) ...[
          const SizedBox(height: 24),
          SectionHeading(topic.title),
          for (final point in topic.points) ...[
            const SizedBox(height: 8),
            _tile(point),
          ],
        ],
        const SizedBox(height: 24),
        const RoadmapPointTile(
          icon: Icons.workspace_premium_outlined,
          title: 'Final certificate',
        ),
      ],
    );
  }

  Widget _tile(LearningPoint point) {
    final isQuiz = point is QuizPoint;
    return RoadmapPointTile(
      icon: isQuiz ? Icons.quiz_outlined : Icons.menu_book_outlined,
      title: point.title,
      label: isQuiz ? 'Quiz' : 'Lesson',
    );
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
