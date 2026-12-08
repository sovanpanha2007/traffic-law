import 'package:traffic_law/model/learning_point.dart';
import 'package:traffic_law/model/localized_text.dart';

class LearningTopic {
  final String id;
  final LocalizedText title;
  final String? iconPath;
  final List<LearningPoint> points;

  const LearningTopic({
    required this.id,
    required this.title,
    this.iconPath,
    required this.points,
  });
}
