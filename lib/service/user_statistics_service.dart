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

  // questions answered so far, right or wrong
  int topicTotal(List<QuizPoint> quizzes) {
    int count = 0;
    for (final point in quizzes) {
      count += point.quiz.answerCount;
    }
    return count;
  }

  // questions of the quizzes not taken yet
  int topicUndone(List<QuizPoint> quizzes) {
    int count = 0;
    for (final point in quizzes) {
      if (point.quiz.answerCount == 0) count += point.quiz.questions.length;
    }
    return count;
  }

  // right answers out of right + wrong + undone; rounded down, so 100 only
  // appears when every quiz is taken and every answer is right
  int topicPercent(List<QuizPoint> quizzes) {
    final all = topicTotal(quizzes) + topicUndone(quizzes);
    if (all == 0) return 0;
    return topicCorrect(quizzes) * 100 ~/ all;
  }

  // only the answered questions count: a quiz not taken yet is not weak
  bool isTopicWeak(List<QuizPoint> quizzes) {
    return topicCorrect(quizzes) * 100 < Quiz.weakPercent * topicTotal(quizzes);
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
