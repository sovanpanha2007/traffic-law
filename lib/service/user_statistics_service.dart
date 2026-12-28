import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/service/user_progress_service.dart';

// The numbers of the Dashboard tab, worked out from the saved progress.
// Nothing here is saved.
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
}
