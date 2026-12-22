import 'package:traffic_law/model/learning/lesson_content.dart';
import 'package:traffic_law/model/quiz/quiz.dart';

abstract class LearningPoint {
  final String id;
  final String title;

  const LearningPoint({required this.id, required this.title});

  factory LearningPoint.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    switch (type) {
      case 'lesson':
        return LessonPoint.fromJson(json);
      case 'quiz':
        return QuizPoint.fromJson(json);
      default:
        throw ArgumentError('Unknown point type: $type');
    }
  }
}

class LessonPoint extends LearningPoint {
  final LessonContent content;

  const LessonPoint({
    required super.id,
    required super.title,
    required this.content,
  });

  factory LessonPoint.fromJson(Map<String, dynamic> json) {
    return LessonPoint(
      id: json['id'] as String,
      title: json['title'] as String,
      content: LessonContent.fromJson(json['content'] as Map<String, dynamic>),
    );
  }
}

class QuizPoint extends LearningPoint {
  final Quiz quiz;

  const QuizPoint({
    required super.id,
    required super.title,
    required this.quiz,
  });

  factory QuizPoint.fromJson(Map<String, dynamic> json) {
    return QuizPoint(
      id: json['id'] as String,
      title: json['title'] as String,
      quiz: Quiz.fromJson(json['quiz'] as Map<String, dynamic>),
    );
  }
}
