import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/learning_point.dart';
import 'package:traffic_law/model/learning_progress.dart';
import 'package:traffic_law/model/learning_topic.dart';
import 'package:traffic_law/model/lesson_content.dart';
import 'package:traffic_law/model/localized_text.dart';
import 'package:traffic_law/model/question.dart';
import 'package:traffic_law/model/quiz.dart';
import 'package:traffic_law/model/quiz_attempt.dart';
import 'package:traffic_law/service/progress_service.dart';
import 'package:traffic_law/service/quiz_service.dart';

void main() {
  final quizService = QuizService();
  final service = ProgressService(quizService: quizService);
  final completedAt = DateTime(2026, 12, 8, 10);

  Quiz buildQuiz({int questionCount = 5, String pointId = 'p_quiz'}) {
    return Quiz(
      id: 'quiz_1',
      learningPointId: pointId,
      questions: [
        for (var i = 1; i <= questionCount; i++)
          Question(
            id: 'q$i',
            text: LocalizedText(en: 'Question $i'),
            options: const [
              AnswerOption(
                id: 'a',
                text: LocalizedText(en: 'A'),
              ),
              AnswerOption(
                id: 'b',
                text: LocalizedText(en: 'B'),
              ),
            ],
            correctOptionId: 'a',
            explanation: LocalizedText(en: 'Because $i'),
            lessonPointId: 'p_lesson',
          ),
      ],
    );
  }

  LessonPoint lesson(String id, {String topicId = 'topic_1'}) => LessonPoint(
    id: id,
    topicId: topicId,
    title: LocalizedText(en: 'Lesson $id'),
    content: const LessonContent(
      blocks: [TextBlock(text: LocalizedText(en: 'Body'))],
    ),
  );

  QuizPoint quizPoint({String id = 'p_quiz', Quiz? quiz}) => QuizPoint(
    id: id,
    topicId: 'topic_1',
    title: LocalizedText(en: 'Quiz $id'),
    quiz: quiz ?? buildQuiz(pointId: id),
  );

  QuizAttempt attemptWith(Quiz quiz, int correct) {
    var attempt = quizService.startAttempt(
      attemptId: 'attempt_1',
      quiz: quiz,
      startedAt: completedAt,
    );
    for (var i = 0; i < quiz.questions.length; i++) {
      attempt = quizService.submitAnswer(
        quiz: quiz,
        attempt: attempt,
        questionId: quiz.questions[i].id,
        optionId: i < correct ? 'a' : 'b',
      );
    }
    return quizService.submitQuiz(
      quiz: quiz,
      attempt: attempt,
      submittedAt: completedAt,
    );
  }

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
      final attempt = attemptWith(point.quiz, 3);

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
      final attempt = attemptWith(point.quiz, 4);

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
        attempt: attemptWith(point.quiz, 4),
        completedAt: completedAt,
      );

      final second = service.recordQuizResult(
        progress: first,
        point: point,
        attempt: attemptWith(point.quiz, 5),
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
          attempt: attemptWith(point.quiz, 5),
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

  group('roadmapPercent', () {
    test('returns 0 when there is no content', () {
      expect(service.roadmapPercent(const [], const []), 0);
    });

    test('returns 0 when nothing is completed', () {
      final topics = [
        LearningTopic(
          id: 'topic_1',
          title: LocalizedText(en: 'Topic'),
          points: [lesson('p1'), lesson('p2')],
        ),
      ];

      expect(service.roadmapPercent(topics, const []), 0);
    });

    test('rounds the percentage down', () {
      final topics = [
        LearningTopic(
          id: 'topic_1',
          title: LocalizedText(en: 'Topic'),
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
          title: LocalizedText(en: 'Topic'),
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
          title: LocalizedText(en: 'Topic'),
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
        title: LocalizedText(en: 'Topic'),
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
        title: LocalizedText(en: 'Topic'),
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
        title: LocalizedText(en: 'Empty'),
        points: const [],
      );

      expect(service.isTopicCompleted(topic, const []), isFalse);
    });
  });
}
