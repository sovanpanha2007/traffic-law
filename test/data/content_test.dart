import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/data/lesson_repository.dart';
import 'package:traffic_law/data/quiz_repository.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/service/user_progress_service.dart';

// Checks the real content files in assets/data/.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<LearningPoint> points = [];
  List<LessonPoint> lessons = [];
  List<Quiz> quizzes = []; // the quiz of each lesson, then the main quiz

  setUpAll(() async {
    for (final topic in await LessonRepository().loadTopics()) {
      points.addAll(topic.points);
    }
    for (final point in points) {
      if (point is LessonPoint) {
        lessons.add(point);
      } else if (point is QuizPoint) {
        quizzes.add(point.quiz);
      }
    }
    quizzes.add(await QuizRepository().loadQuiz());
  });

  test('every lesson is followed by its own quiz', () {
    expect(lessons.length, 25);
    expect(points.length, 50);
    for (int i = 0; i < points.length; i += 2) {
      final lesson = points[i];
      final quiz = points[i + 1] as QuizPoint;
      expect(lesson, isA<LessonPoint>());
      expect(quiz.title, lesson.title);
      for (final question in quiz.quiz.questions) {
        expect(question.lessonPointId, lesson.id);
      }
    }
  });

  test('ids of points, quizzes and questions are different', () {
    List<String> ids = [];
    for (final point in points) {
      ids.add(point.id);
    }
    for (final quiz in quizzes) {
      ids.add(quiz.id);
      for (final question in quiz.questions) {
        ids.add(question.id);
      }
    }
    expect(ids.toSet().length, ids.length);
  });

  test('every lesson and quiz is valid', () {
    for (final lesson in lessons) {
      lesson.validate();
      expect(lesson.cards, isNotEmpty);
    }
    for (final quiz in quizzes) {
      UserProgressService().validateQuiz(quiz);
    }
  });

  test('every question links to a lesson that exists', () {
    List<String> lessonIds = [];
    for (final lesson in lessons) {
      lessonIds.add(lesson.id);
    }
    for (final quiz in quizzes) {
      for (final question in quiz.questions) {
        expect(lessonIds, contains(question.lessonPointId));
      }
    }
  });

  test('a question has a picture on all of its options or on none', () {
    for (final quiz in quizzes) {
      for (final question in quiz.questions) {
        int count = 0;
        for (final option in question.options) {
          if (option.imagePath != null) {
            count++;
          }
        }
        expect(
          count == 0 || count == question.options.length,
          isTrue,
          reason: question.id,
        );
      }
    }
  });

  test('every quiz has a badge picture', () async {
    for (final quiz in quizzes) {
      expect(quiz.imagePath, isNotNull, reason: quiz.id);
      final data = await rootBundle.load(quiz.imagePath!);
      expect(data.lengthInBytes, greaterThan(0), reason: quiz.id);
    }
  });

  test('every picture can be loaded', () async {
    List<String?> paths = [];
    for (final lesson in lessons) {
      for (final card in lesson.cards) {
        paths.add(card.imagePath);
      }
    }
    for (final quiz in quizzes) {
      for (final question in quiz.questions) {
        paths.add(question.imagePath);
        for (final option in question.options) {
          paths.add(option.imagePath);
        }
      }
    }

    final pictures = paths.whereType<String>().toSet();
    expect(pictures, isNotEmpty);
    for (final path in pictures) {
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(0), reason: path);
    }
  });
}
