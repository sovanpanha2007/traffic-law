import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/data/lesson_repository.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/service/user_progress_service.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';

import '../support/fixtures.dart';

void main() {
  final service = UserProgressService();

  QuizPoint quizPoint(String id) =>
      QuizPoint(id: id, title: 'Quiz $id', quiz: buildQuiz());

  // topic_1: p1 lesson, p2 quiz, p3 lesson. topic_2: p4 quiz, p5 lesson.
  final topics = [
    LearningTopic(
      id: 'topic_1',
      title: 'Traffic Signs',
      points: [lesson('p1'), quizPoint('p2'), lesson('p3')],
    ),
    LearningTopic(
      id: 'topic_2',
      title: 'Driving Rules',
      points: [quizPoint('p4'), lesson('p5')],
    ),
  ];
  final first = topics.first.points;
  final second = topics.last.points;

  group('isAvailable', () {
    test('makes the first point available with no progress', () {
      expect(service.isAvailable(topics, first.first, const []), isTrue);
    });

    test('locks the next point while the previous one is not completed', () {
      expect(service.isAvailable(topics, first[1], const []), isFalse);
      expect(service.isAvailable(topics, first[2], const []), isFalse);
    });

    test('unlocks the next point after the previous one is completed', () {
      final progress = [done('p1')];

      expect(service.isAvailable(topics, first[1], progress), isTrue);
      expect(service.isAvailable(topics, first[2], progress), isFalse);
    });

    test('locks the first point of a topic until the topic before is done', () {
      final almost = [done('p1'), done('p2')];

      expect(service.isAvailable(topics, second.first, const []), isFalse);
      expect(service.isAvailable(topics, second.first, almost), isFalse);
      expect(
        service.isAvailable(topics, second.first, [...almost, done('p3')]),
        isTrue,
      );
    });

    test('keeps a completed point available', () {
      final progress = [done('p1')];

      expect(service.isAvailable(topics, first[0], progress), isTrue);
    });

    test('keeps a completed point available after a gap', () {
      expect(service.isAvailable(topics, first[1], [done('p2')]), isTrue);
    });

    test('rejects a point that is not on the roadmap', () {
      expect(
        () => service.isAvailable(topics, lesson('other'), const []),
        throwsArgumentError,
      );
    });
  });

  group('isFinalAvailable', () {
    test('is true only when every quiz is passed', () {
      expect(service.isFinalAvailable(topics, const []), isFalse);
      expect(service.isFinalAvailable(topics, [done('p2')]), isFalse);
      expect(
        service.isFinalAvailable(topics, [done('p2'), done('p4')]),
        isTrue,
      );
    });

    test('is false on a roadmap with no quiz', () {
      expect(service.isFinalAvailable(const [], const []), isFalse);
    });
  });

  group('nextAvailablePoint', () {
    test('returns the first point when nothing is completed', () {
      expect(service.nextAvailablePoint(topics, const [])?.id, 'p1');
    });

    test('skips completed points', () {
      final progress = [done('p1'), done('p2')];

      expect(service.nextAvailablePoint(topics, progress)?.id, 'p3');
    });

    test('goes on to the next topic', () {
      final progress = [done('p1'), done('p2'), done('p3')];

      expect(service.nextAvailablePoint(topics, progress)?.id, 'p4');
    });

    test('returns null when every point is completed', () {
      final progress = [for (var i = 1; i <= 5; i++) done('p$i')];

      expect(service.nextAvailablePoint(topics, progress), isNull);
    });
  });

  group('buildExam', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    List<String> ids(Quiz exam) => [for (final q in exam.questions) q.id];

    test('takes 50 different questions of the real quizzes', () async {
      final real = await LessonRepository().loadTopics();
      final all = {
        for (final topic in real)
          for (final point in topic.points.whereType<QuizPoint>())
            for (final question in point.quiz.questions) question.id,
      };
      final exam = service.buildExam(real, Random(1));

      expect(ids(exam), hasLength(50));
      expect(ids(exam).toSet(), hasLength(50));
      expect(all, containsAll(ids(exam)));
      expect(exam.type, QuizType.finalExam);
      expect(exam.timeLimit, const Duration(hours: 1));
      expect(exam.passCount, 40);
      service.validateQuiz(exam);
    });

    test('gives other questions on the next try', () async {
      final real = await LessonRepository().loadTopics();
      final random = Random(1);
      final firstTry = ids(service.buildExam(real, random)).toSet();
      final secondTry = ids(service.buildExam(real, random)).toSet();

      expect(secondTry, isNot(firstTry));
    });

    test('uses every question when there are fewer than 50', () {
      final small = [
        LearningTopic(
          id: 't',
          title: 'T',
          points: [lesson('p1'), quizPoint('p2')],
        ),
      ];
      final exam = service.buildExam(small, Random(1));

      expect(ids(exam), unorderedEquals(['q1', 'q2', 'q3', 'q4']));
    });
  });

  group('lessonBefore', () {
    List<LearningTopic> path(List<LearningPoint> points) => [
      LearningTopic(id: 'topic', title: 'Topic', points: points),
    ];

    test('returns the lesson right before the quiz', () {
      expect(service.lessonBefore(topics, first[1] as QuizPoint)?.id, 'p1');
    });

    test('finds the lesson at the end of the topic before', () {
      expect(service.lessonBefore(topics, second.first as QuizPoint)?.id, 'p3');
    });

    test('returns null when the quiz is first or follows another quiz', () {
      final quizzes = path([quizPoint('q1'), quizPoint('q2')]);

      expect(service.lessonBefore(quizzes, quizPoint('q1')), isNull);
      expect(service.lessonBefore(quizzes, quizPoint('q2')), isNull);
    });

    test('rejects a quiz that is not on the roadmap', () {
      expect(
        () => service.lessonBefore(topics, quizPoint('other')),
        throwsArgumentError,
      );
    });
  });
}
