import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';

class RoadmapService {
  List<LearningPoint> pointsOf(LearningTopic topic) => topic.points;

  bool isCompleted(LearningPoint point, List<LearningProgress> progress) =>
      progress.any((p) => p.pointId == point.id);

  bool isAvailable(
    LearningTopic topic,
    LearningPoint point,
    List<LearningProgress> progress,
  ) {
    final index = topic.points.indexWhere((p) => p.id == point.id);
    if (index < 0) {
      throw ArgumentError(
        'Point ${point.id} does not belong to topic ${topic.id}',
      );
    }
    if (index == 0 || isCompleted(point, progress)) return true;
    return isCompleted(topic.points[index - 1], progress);
  }

  LearningPoint? nextAvailablePoint(
    LearningTopic topic,
    List<LearningProgress> progress,
  ) {
    for (final point in topic.points) {
      if (!isCompleted(point, progress) &&
          isAvailable(topic, point, progress)) {
        return point;
      }
    }
    return null;
  }

  int completedCount(LearningTopic topic, List<LearningProgress> progress) =>
      topic.points.where((p) => isCompleted(p, progress)).length;
}
