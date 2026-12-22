import 'package:traffic_law/service/user_progress_service.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/known_card.dart';
import 'package:traffic_law/model/learning/lesson_card.dart';
import 'package:traffic_law/model/quiz/question.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';

final startedAt = DateTime(2026, 12, 8, 9);
final submittedAt = DateTime(2026, 12, 8, 9, 10);
final completedAt = DateTime(2026, 12, 8, 10);

Quiz buildQuiz({
  int questionCount = 4,
  String id = 'quiz_1',
  String pointId = 'point_1',
}) {
  return Quiz(
    id: id,
    questions: [
      for (var i = 1; i <= questionCount; i++)
        Question(
          id: 'q$i',
          text: 'Question $i',
          options: const [
            AnswerOption(id: 'a', text: 'A'),
            AnswerOption(id: 'b', text: 'B'),
          ],
          correctOptionId: 'a',
          explanation: 'Explanation $i',
          lessonPointId: pointId,
        ),
    ],
  );
}

// The first `correct` questions get the right option, the rest the wrong one.
QuizAttempt answerAll(
  Quiz quiz, {
  required int correct,
  String attemptId = 'attempt_1',
}) {
  final service = UserProgressService();
  var attempt = service.startAttempt(
    attemptId: attemptId,
    quiz: quiz,
    startedAt: startedAt,
  );
  for (var i = 0; i < quiz.questions.length; i++) {
    attempt = service.submitAnswer(
      quiz: quiz,
      attempt: attempt,
      questionId: quiz.questions[i].id,
      optionId: i < correct ? 'a' : 'b',
      answeredAt: startedAt,
    );
  }
  return service.submitQuiz(
    quiz: quiz,
    attempt: attempt,
    submittedAt: submittedAt,
  );
}

// Card ids are '<point id>-c1', '<point id>-c2', ...
LessonPoint lesson(String id, {int cardCount = 3}) => LessonPoint(
  id: id,
  title: 'Lesson $id',
  cards: [
    for (var i = 1; i <= cardCount; i++)
      LessonCard(
        id: '$id-c$i',
        title: 'Card $i',
        body: 'Body $i',
        article: 'Article $i',
      ),
  ],
);

KnownCard knownCard(String pointId, String cardId) =>
    KnownCard(pointId: pointId, cardId: cardId, knownAt: completedAt);

// Every card of the point, known.
List<KnownCard> allKnown(LessonPoint point) => [
  for (final card in point.cards) knownCard(point.id, card.id),
];

LearningProgress done(String pointId) =>
    LearningProgress(pointId: pointId, completedAt: completedAt);
