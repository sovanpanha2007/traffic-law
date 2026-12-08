import 'package:traffic_law/model/lesson_content.dart';
import 'package:traffic_law/model/localized_text.dart';
import 'package:traffic_law/model/quiz.dart';

abstract class LearningPoint {
  final String id;
  final String topicId;
  final LocalizedText title;

  const LearningPoint({
    required this.id,
    required this.topicId,
    required this.title,
  });
}

class LessonPoint extends LearningPoint {
  final LessonContent content;

  const LessonPoint({
    required super.id,
    required super.topicId,
    required super.title,
    required this.content,
  });
}

class QuizPoint extends LearningPoint {
  final Quiz quiz;

  const QuizPoint({
    required super.id,
    required super.topicId,
    required super.title,
    required this.quiz,
  });
}
