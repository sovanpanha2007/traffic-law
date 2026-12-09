import 'package:traffic_law/model/learning/learning_point.dart';

class LearningTopic {
  final String id;
  final String title;
  final String? iconPath;
  final List<LearningPoint> points;

  const LearningTopic({
    required this.id,
    required this.title,
    this.iconPath,
    required this.points,
  });
}
