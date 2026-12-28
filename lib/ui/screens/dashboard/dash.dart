import 'package:flutter/material.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/service/user_progress_service.dart';
import 'package:traffic_law/service/user_statistics_service.dart';
import 'package:traffic_law/ui/theme/theme.dart';

class Dash extends StatelessWidget {
  final List<LearningTopic> topics;
  final List<LearningProgress> progress;

  const Dash({super.key, required this.topics, required this.progress});

  @override
  Widget build(BuildContext context) {
    final service = UserProgressService();
    final stats = UserStatisticsService();
    final lessons = stats.lessons(topics);
    final quizzes = stats.quizzes(topics);

    return Container(
      color: AppTheme.primary,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${service.roadmapPercent(topics, progress)}%',
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (int i = 0; i < topics.length; i++)
                Expanded(
                  child: Container(
                    height: 6,
                    margin: EdgeInsets.only(
                      right: i == topics.length - 1 ? 0 : 6,
                    ),
                    color: service.isTopicCompleted(topics[i], progress)
                        ? Colors.white
                        : AppTheme.primaryLight,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _Count(
                label: 'topics',
                done: stats.completedTopics(topics, progress),
                total: topics.length,
              ),
              _Count(
                label: 'lessons',
                done: stats.completedOf(lessons, progress),
                total: lessons.length,
              ),
              _Count(
                label: 'quizzes',
                done: stats.completedOf(quizzes, progress),
                total: quizzes.length,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// One number under the dashes, e.g. "5/12 topics".
class _Count extends StatelessWidget {
  const _Count({required this.label, required this.done, required this.total});

  final String label;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            '$done/$total',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
