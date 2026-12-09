import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/service/progress_service.dart';

class RoadmapService {
  final ProgressService progressService;

  const RoadmapService({required this.progressService});
  //helper : (can the learner open this step???) for nextAvailable 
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
    if (index == 0 || progressService.isPointCompleted(point.id, progress)) {
      return true;
    }
    return progressService.isPointCompleted(
      topic.points[index - 1].id,
      progress,
    );
  }
  // check availbality of next point
  LearningPoint? nextAvailablePoint(
    LearningTopic topic,
    List<LearningProgress> progress,
  ) {
    for (final point in topic.points) {
      if (!progressService.isPointCompleted(point.id, progress) &&
          isAvailable(topic, point, progress)) {
        return point;
      }
    }
    return null;
  }
}
