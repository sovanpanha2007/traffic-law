import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';
import 'package:traffic_law/service/quiz_service.dart';

class ProgressService {
  final QuizService quizService;

  const ProgressService({required this.quizService});

  bool isPointCompleted(String pointId, List<LearningProgress> progress) =>
      progress.any((p) => p.pointId == pointId);

  List<LearningProgress> completeLesson(
    List<LearningProgress> progress,
    LessonPoint point,
    DateTime completedAt,
  ) {
    if (isPointCompleted(point.id, progress)) return progress;
    return [
      ...progress,
      LearningProgress(
        pointId: point.id,
        topicId: point.topicId,
        completedAt: completedAt,
      ),
    ];
  }

  List<LearningProgress> recordQuizResult({
    required List<LearningProgress> progress,
    required QuizPoint point,
    required QuizAttempt attempt,
    required DateTime completedAt,
  }) {
    if (point.quiz.learningPointId != point.id) {
      throw ArgumentError(
        'Quiz ${point.quiz.id} is not linked to point ${point.id}',
      );
    }
    if (!quizService.isPassed(point.quiz, attempt)) return progress;
    if (isPointCompleted(point.id, progress)) return progress;
    return [
      ...progress,
      LearningProgress(
        pointId: point.id,
        topicId: point.topicId,
        completedAt: completedAt,
      ),
    ];
  }

  int completedPoints(
    List<LearningTopic> topics,
    List<LearningProgress> progress,
  ) {
    return topics
        .expand((topic) => topic.points)
        .where((point) => isPointCompleted(point.id, progress))
        .length;
  }

  int totalPoints(List<LearningTopic> topics) =>
      topics.fold(0, (total, topic) => total + topic.points.length);

  int roadmapPercent(
    List<LearningTopic> topics,
    List<LearningProgress> progress,
  ) {
    final total = totalPoints(topics);
    if (total == 0) return 0;
    // Rounds down so 100 only appears when every point is done.
    return completedPoints(topics, progress) * 100 ~/ total;
  }

  bool isTopicCompleted(LearningTopic topic, List<LearningProgress> progress) {
    if (topic.points.isEmpty) return false;
    return topic.points.every((point) => isPointCompleted(point.id, progress));
  }
}
