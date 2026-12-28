import 'package:flutter/material.dart';
import 'package:traffic_law/model/achievement/certificate.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';
import 'package:traffic_law/service/user_progress_service.dart';
import 'package:traffic_law/ui/theme/theme.dart';
import 'package:traffic_law/ui/screens/dashboard/dash.dart';
import 'package:traffic_law/ui/screens/dashboard/topic_performence.dart';
import 'package:traffic_law/ui/screens/dashboard/up_next.dart';

class DashBoard extends StatelessWidget {
  final List<LearningTopic> topics;
  final List<LearningProgress> progress;
  final Map<String, List<QuizAttempt>> attempts; // by quiz id
  final ValueChanged<LearningPoint> onOpenPoint;
  final VoidCallback onOpenFinal; // the exam, or the certificate once earned
  final Certificate? certificate; // null = not earned yet

  const DashBoard({
    super.key,
    required this.topics,
    required this.progress,
    required this.attempts,
    required this.onOpenPoint,
    required this.onOpenFinal,
    this.certificate,
  });

  // The next step: a lesson or quiz, then the exam, then the certificate.
  Widget _upNext() {
    final next = UserProgressService().nextAvailablePoint(topics, progress);
    if (next != null) {
      return UpNext(
        label: next is QuizPoint ? 'Quiz' : 'Lesson',
        title: next.title,
        button: progress.isEmpty ? 'Start your first lesson' : 'Continue',
        onTap: () => onOpenPoint(next),
      );
    }
    final earned = certificate != null;
    return UpNext(
      label: earned ? 'All done' : 'Last step',
      title: earned ? 'Certificate' : 'Final exam',
      button: earned ? 'View certificate' : 'Take the final exam',
      onTap: onOpenFinal,
    );
  }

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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Up Next',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
                SizedBox(height: 8),
                _upNext(),
                const SizedBox(height: 16),
                TopicPerformence(
                  topics: topics,
                  progress: progress,
                  attempts: attempts,
                  onOpenPoint: onOpenPoint,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
