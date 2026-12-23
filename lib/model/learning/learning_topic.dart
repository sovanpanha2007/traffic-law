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

  factory LearningTopic.fromJson(Map<String, dynamic> json) {
    final pointsJson = json['points'] as List<dynamic>;
    return LearningTopic(
      id: json['id'] as String,
      title: json['title'] as String,
      iconPath: json['iconPath'] as String?,
      points: pointsJson
          .map((p) => LearningPoint.fromJson(p as Map<String, dynamic>))
          .toList(),
    );
  }
}
