import 'package:flutter/material.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/ui/theme/theme.dart';
import 'package:traffic_law/ui/screens/dashboard/dash.dart';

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
          Dash(topics: topics, progress: progress),
          const SizedBox(height: 16),

        ],
      ),
    );
  }
}
