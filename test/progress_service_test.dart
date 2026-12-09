import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';
import 'package:traffic_law/service/progress_service.dart';
import 'package:traffic_law/service/quiz_service.dart';

import 'support/fixtures.dart';

void main() {
  final service = ProgressService(quizService: QuizService());

  QuizPoint quizPoint({String id = 'p_quiz', Quiz? quiz}) => QuizPoint(
    id: id,
    topicId: 'topic_1',
    title: 'Quiz $id',
    quiz: quiz ?? buildQuiz(pointId: id),
  );

  group('completeLesson', () {
    test('adds progress for the lesson point', () {
      final point = lesson('p1');

      final progress = service.completeLesson(const [], point, completedAt);

      expect(progress, hasLength(1));
      expect(progress.single.pointId, 'p1');
      expect(progress.single.topicId, 'topic_1');
      expect(progress.single.completedAt, completedAt);
    });

    test('does not add the same lesson twice', () {
      final point = lesson('p1');
      final first = service.completeLesson(const [], point, completedAt);

      final second = service.completeLesson(first, point, completedAt);

      expect(second, hasLength(1));
    });
  });

  group('recordQuizResult', () {
    test('does not complete the point when the attempt fails', () {
      final point = quizPoint();
      final attempt = answerAll(point.quiz, correct: 3);

      final progress = service.recordQuizResult(
        progress: const [],
        point: point,
        attempt: attempt,
        completedAt: completedAt,
      );

      expect(progress, isEmpty);
    });

    test('completes the point when the attempt passes', () {
      final point = quizPoint();
      final attempt = answerAll(point.quiz, correct: 4);

      final progress = service.recordQuizResult(
        progress: const [],
        point: point,
        attempt: attempt,
        completedAt: completedAt,
      );

      expect(progress, hasLength(1));
      expect(progress.single.pointId, 'p_quiz');
    });

    test('keeps a single progress entry after two passing attempts', () {
      final point = quizPoint();
      final first = service.recordQuizResult(
        progress: const [],
        point: point,
        attempt: answerAll(point.quiz, correct: 4),
        completedAt: completedAt,
      );

      final second = service.recordQuizResult(
        progress: first,
        point: point,
        attempt: answerAll(point.quiz, correct: 4),
        completedAt: completedAt,
      );

      expect(second, hasLength(1));
    });

    test('rejects a quiz linked to a different point', () {
      final point = quizPoint(quiz: buildQuiz(pointId: 'another_point'));

      expect(
        () => service.recordQuizResult(
          progress: const [],
          point: point,
          attempt: answerAll(point.quiz, correct: 4),
          completedAt: completedAt,
        ),
        throwsArgumentError,
      );
    });

    test('rejects an attempt of another quiz', () {
      final attempt = QuizAttempt(
        id: 'attempt_1',
        quizId: 'other_quiz',
        startedAt: completedAt,
        submittedAt: completedAt,
      );

      expect(
        () => service.recordQuizResult(
          progress: const [],
          point: quizPoint(),
          attempt: attempt,
          completedAt: completedAt,
        ),
        throwsArgumentError,
      );
    });
  });

  group('completedPoints', () {
    test('counts only the points of the given topics', () {
      final topic = LearningTopic(
        id: 'topic_1',
        title: 'Topic',
        points: [lesson('p1'), lesson('p2')],
      );
      final progress = [done('p1'), done('other', topicId: 'topic_2')];

      expect(service.completedPoints([topic], progress), 1);
    });
  });

  group('roadmapPercent', () {
    test('returns 0 when there is no content', () {
      expect(service.roadmapPercent(const [], const []), 0);
    });

    test('returns 0 when nothing is completed', () {
      final topics = [
        LearningTopic(
          id: 'topic_1',
          title: 'Topic',
          points: [lesson('p1'), lesson('p2')],
        ),
      ];

      expect(service.roadmapPercent(topics, const []), 0);
    });

    test('rounds the percentage down', () {
      final topics = [
        LearningTopic(
          id: 'topic_1',
          title: 'Topic',
          points: [lesson('p1'), lesson('p2'), lesson('p3')],
        ),
      ];
      final progress = [
        LearningProgress(
          pointId: 'p1',
          topicId: 'topic_1',
          completedAt: completedAt,
        ),
      ];

      expect(service.roadmapPercent(topics, progress), 33);
    });

    test('stays below 100 while one point is missing', () {
      final topics = [
        LearningTopic(
          id: 'topic_1',
          title: 'Topic',
          points: [for (var i = 1; i <= 200; i++) lesson('p$i')],
        ),
      ];
      final progress = [
        for (var i = 1; i <= 199; i++)
          LearningProgress(
            pointId: 'p$i',
            topicId: 'topic_1',
            completedAt: completedAt,
          ),
      ];

      expect(service.roadmapPercent(topics, progress), 99);
    });

    test('returns 100 when every point is completed', () {
      final topics = [
        LearningTopic(
          id: 'topic_1',
          title: 'Topic',
          points: [lesson('p1'), lesson('p2')],
        ),
      ];
      final progress = [
        LearningProgress(
          pointId: 'p1',
          topicId: 'topic_1',
          completedAt: completedAt,
        ),
        LearningProgress(
          pointId: 'p2',
          topicId: 'topic_1',
          completedAt: completedAt,
        ),
      ];

      expect(service.roadmapPercent(topics, progress), 100);
    });
  });

  group('isTopicCompleted', () {
    test('is false while one point is missing', () {
      final topic = LearningTopic(
        id: 'topic_1',
        title: 'Topic',
        points: [lesson('p1'), lesson('p2')],
      );
      final progress = [
        LearningProgress(
          pointId: 'p1',
          topicId: 'topic_1',
          completedAt: completedAt,
        ),
      ];

      expect(service.isTopicCompleted(topic, progress), isFalse);
    });

    test('is true when every point is completed', () {
      final topic = LearningTopic(
        id: 'topic_1',
        title: 'Topic',
        points: [lesson('p1'), lesson('p2')],
      );
      final progress = [
        LearningProgress(
          pointId: 'p1',
          topicId: 'topic_1',
          completedAt: completedAt,
        ),
        LearningProgress(
          pointId: 'p2',
          topicId: 'topic_1',
          completedAt: completedAt,
        ),
      ];

      expect(service.isTopicCompleted(topic, progress), isTrue);
    });

    test('is false for a topic with no points', () {
      final topic = LearningTopic(
        id: 'topic_1',
        title: 'Empty',
        points: const [],
      );

      expect(service.isTopicCompleted(topic, const []), isFalse);
    });
  });
}
