import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_progress.dart';
import 'package:traffic_law/model/learning/lesson_content.dart';
import 'package:traffic_law/model/quiz/question.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';
import 'package:traffic_law/service/quiz_service.dart';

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
    learningPointId: pointId,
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
  final service = QuizService();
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

LessonPoint lesson(String id, {String topicId = 'topic_1'}) => LessonPoint(
  id: id,
  topicId: topicId,
  title: 'Lesson $id',
  content: const LessonContent(blocks: [TextBlock(text: 'Body')]),
);

LearningProgress done(String pointId, {String topicId = 'topic_1'}) =>
    LearningProgress(
      pointId: pointId,
      topicId: topicId,
      completedAt: completedAt,
    );
