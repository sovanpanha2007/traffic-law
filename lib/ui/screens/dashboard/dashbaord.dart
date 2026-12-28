import 'package:flutter/material.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/ui/theme/theme.dart';
import 'package:traffic_law/service/user_progress_service.dart';

class DashBoard extends StatelessWidget {
  final List<LearningTopic> topics;
  final List<LearningProgress> progress;

  const DashBoard({super.key, required this.topics, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Dashboard'),
      ),
      body: ListView(
        children: [
          _Dash(topics: topics, progress: progress),
          const SizedBox(height: 16),

        ],
      ),
    );
  }
}

class _Dash extends StatelessWidget {
  final List<LearningTopic> topics;
  final List<LearningProgress> progress;

  const _Dash({required this.topics, required this.progress});

  @override
  Widget build(BuildContext context) {
    final service = UserProgressService();
    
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
                    margin: EdgeInsets.only(right: i == topics.length - 1 ? 0 : 6),
                    color: service.isTopicCompleted(topics[i], progress)
                        ? Colors.white
                        : AppTheme.primaryLight,
                  ),
                ),
            ],
          )
        ],
      )

    );
  }
}