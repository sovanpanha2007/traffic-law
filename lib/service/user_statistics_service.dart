import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';
import 'package:traffic_law/service/user_progress_service.dart';

// The numbers of the Dashboard tab, worked out from the saved progress and
// attempts. Nothing here is saved.
class UserStatisticsService {
  final _progressService = UserProgressService();

  int completedTopics(
    List<LearningTopic> topics,
    List<LearningProgress> progress,
  ) {
    return topics
        .where((topic) => _progressService.isTopicCompleted(topic, progress))
        .length;
  }

  List<LessonPoint> lessons(List<LearningTopic> topics) => [
    for (final topic in topics) ...topic.points.whereType<LessonPoint>(),
  ];

  List<QuizPoint> quizzes(List<LearningTopic> topics) => [
    for (final topic in topics) ...topic.points.whereType<QuizPoint>(),
  ];

  // how many of these lessons or quizzes are finished
  int completedOf(List<LearningPoint> points, List<LearningProgress> progress) {
    return points
        .where((point) => _progressService.isPointCompleted(point.id, progress))
        .length;
  }

  // The quizzes below are those of one topic, with their saved attempts.

  int topicCorrect(List<QuizPoint> quizzes) {
    int count = 0;
    for (final point in quizzes) {
      count += point.quiz.correctCount;
    }
    return count;
  }

  int topicTotal(List<QuizPoint> quizzes) {
    int count = 0;
    for (final point in quizzes) {
      count += point.quiz.answerCount;
    }
    return count;
  }

  // rounded down, so 100 only appears when every answer is right
  int topicPercent(List<QuizPoint> quizzes) {
    final total = topicTotal(quizzes);
    if (total == 0) return 0;
    return topicCorrect(quizzes) * 100 ~/ total;
  }

  // no answers yet is not weak
  bool isTopicWeak(List<QuizPoint> quizzes) {
    return topicTotal(quizzes) > 0 && topicPercent(quizzes) < Quiz.weakPercent;
  }

  // started = one step done, or one quiz tried
  bool isTopicStarted(
    LearningTopic topic,
    List<LearningProgress> progress,
    Map<String, List<QuizAttempt>> attempts,
  ) {
    final quizzes = _progressService.quizPoints([topic], attempts);
    return completedOf(topic.points, progress) > 0 || topicTotal(quizzes) > 0;
  }
}
