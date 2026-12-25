import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';
import 'package:traffic_law/service/user_progress_service.dart';

import '../support/fixtures.dart';

void main() {
  group('isPassedBy', () {
    test('passes at exactly the pass percentage', () {
      final quiz = buildQuiz(questionCount: 5);

      expect(quiz.isPassedBy(answerAll(quiz, correct: 4)), isTrue);
    });

    test('fails below the pass percentage', () {
      final quiz = buildQuiz(questionCount: 4);

      expect(quiz.isPassedBy(answerAll(quiz, correct: 3)), isFalse);
    });

    test('fails an attempt that was not submitted', () {
      final quiz = buildQuiz();
      final attempt = UserProgressService().startAttempt(
        attemptId: 'attempt_1',
        quiz: quiz,
        startedAt: startedAt,
      );

      expect(quiz.isPassedBy(attempt), isFalse);
    });

    test('fails a quiz that has no questions', () {
      final quiz = buildQuiz(questionCount: 0);
      final attempt = QuizAttempt(
        id: 'attempt_1',
        startedAt: startedAt,
        submittedAt: submittedAt,
      );

      expect(quiz.isPassedBy(attempt), isFalse);
    });
  });

  test('passCount rounds up and matches the pass rule', () {
    expect(buildQuiz(questionCount: 4).passCount, 4);
    expect(buildQuiz(questionCount: 10).passCount, 8);
    expect(buildQuiz(questionCount: 40).passCount, 32);

    final quiz = buildQuiz(questionCount: 7);
    expect(quiz.passCount, 6);
    expect(quiz.isPassedBy(answerAll(quiz, correct: 6)), isTrue);
    expect(quiz.isPassedBy(answerAll(quiz, correct: 5)), isFalse);
  });
}
