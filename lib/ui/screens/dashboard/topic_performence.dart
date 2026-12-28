import 'package:flutter/material.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';
import 'package:traffic_law/service/user_progress_service.dart';
import 'package:traffic_law/service/user_statistics_service.dart';
import 'package:traffic_law/ui/screens/dashboard/topic_sheet.dart';
import 'package:traffic_law/ui/theme/theme.dart';
import 'package:traffic_law/ui/widgets/answer_bar.dart';

// One row for each topic the learner has started. Tap it to see its quizzes.
class TopicPerformence extends StatelessWidget {
  final List<LearningTopic> topics;
  final List<LearningProgress> progress;
  final Map<String, List<QuizAttempt>> attempts; // by quiz id
  final ValueChanged<LearningPoint> onShowPoint; // on the roadmap

  const TopicPerformence({
    super.key,
    required this.topics,
    required this.progress,
    required this.attempts,
    required this.onShowPoint,
  });

  // the quizzes of one topic, with their saved attempts
  List<QuizPoint> _quizzesOf(LearningTopic topic) {
    return UserProgressService().quizPoints([topic], attempts);
  }

  void _openTopic(BuildContext context, LearningTopic topic) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.background,
      isScrollControlled: true, // as tall as its content
      builder: (sheetContext) => TopicSheet(
        title: topic.title,
        quizzes: _quizzesOf(topic),
        progress: progress,
        canOpen: (quiz) =>
            UserProgressService().isAvailable(topics, quiz, progress),
        onShowQuiz: (quiz) {
          Navigator.pop(sheetContext);
          onShowPoint(quiz);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = UserStatisticsService();
    final List<LearningTopic> started = [];
    for (final topic in topics) {
      if (service.isTopicStarted(topic, progress, attempts)) {
        started.add(topic);
      }
    }
    final notStarted = topics.length - started.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Topic Performance',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        for (final topic in started)
          _TopicRow(
            title: topic.title,
            quizzes: _quizzesOf(topic),
            onTap: () => _openTopic(context, topic),
          ),
        if (notStarted > 0)
          Text(
            notStarted == 1
                ? '1 topic not started'
                : '$notStarted topics not started',
            style: const TextStyle(fontSize: 14, color: AppTheme.textSub),
          ),
      ],
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({
    required this.title,
    required this.quizzes,
    required this.onTap,
  });

  final String title;
  final List<QuizPoint> quizzes; // of this topic, with their attempts
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final service = UserStatisticsService();
    final correct = service.topicCorrect(quizzes);
    final total = service.topicTotal(quizzes);
    final hasScore = total > 0;
    return GestureDetector(
      behavior: HitTestBehavior.opaque, // the empty space is tappable too
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: const TextStyle(fontSize: 16)),
                ),
                if (service.isTopicWeak(quizzes)) const _WeakTag(),
                const SizedBox(width: 8),
                Text(
                  hasScore
                      ? '${service.topicPercent(quizzes)}%'
                      : 'No quiz score yet',
                  style: TextStyle(
                    fontSize: hasScore ? 16 : 14,
                    color: hasScore ? AppTheme.textMain : AppTheme.textSub,
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppTheme.textSub),
              ],
            ),
            const SizedBox(height: 8),
            AnswerBar(
              correct: correct,
              wrong: total - correct,
              undone: service.topicUndone(quizzes),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeakTag extends StatelessWidget {
  const _WeakTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.weakBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'weak',
        style: TextStyle(fontSize: 14, color: AppTheme.weak),
      ),
    );
  }
}
