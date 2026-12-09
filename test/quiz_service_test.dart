import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/quiz/question.dart';
import 'package:traffic_law/model/quiz/quiz.dart';
import 'package:traffic_law/model/quiz/quiz_attempt.dart';
import 'package:traffic_law/model/quiz/user_answer.dart';
import 'package:traffic_law/service/quiz_service.dart';

void main() {
  final service = QuizService();
  final startedAt = DateTime(2026, 12, 8, 9);
  final submittedAt = DateTime(2026, 12, 8, 9, 10);

  Quiz buildQuiz({int questionCount = 4, String id = 'quiz_1'}) {
    return Quiz(
      id: id,
      learningPointId: 'point_1',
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
            lessonPointId: 'point_1',
          ),
      ],
    );
  }

  QuizAttempt answerAll(
    Quiz quiz, {
    required int correct,
    String attemptId = 'attempt_1',
  }) {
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
      );
    }
    return service.submitQuiz(
      quiz: quiz,
      attempt: attempt,
      submittedAt: submittedAt,
    );
  }

  group('startAttempt', () {
    test('creates an empty attempt that is not submitted', () {
      final quiz = buildQuiz();
      final attempt = service.startAttempt(
        attemptId: 'attempt_1',
        quiz: quiz,
        startedAt: startedAt,
      );

      expect(attempt.id, 'attempt_1');
      expect(attempt.quizId, quiz.id);
      expect(attempt.startedAt, startedAt);
      expect(attempt.answers, isEmpty);
      expect(attempt.isSubmitted, isFalse);
      expect(quiz.attempts, isEmpty);
    });
  });

  group('submitAnswer', () {
    test('marks a correct answer as correct', () {
      final quiz = buildQuiz();
      var attempt = service.startAttempt(
        attemptId: 'attempt_1',
        quiz: quiz,
        startedAt: startedAt,
      );

      attempt = service.submitAnswer(
        quiz: quiz,
        attempt: attempt,
        questionId: 'q1',
        optionId: 'a',
      );

      expect(attempt.answers.single.isCorrect, isTrue);
      expect(attempt.correctCount, 1);
      expect(attempt.wrongCount, 0);
    });

    test('marks a wrong answer as wrong', () {
      final quiz = buildQuiz();
      var attempt = service.startAttempt(
        attemptId: 'attempt_1',
        quiz: quiz,
        startedAt: startedAt,
      );

      attempt = service.submitAnswer(
        quiz: quiz,
        attempt: attempt,
        questionId: 'q1',
        optionId: 'b',
      );

      expect(attempt.answers.single.isCorrect, isFalse);
      expect(attempt.correctCount, 0);
      expect(attempt.wrongCount, 1);
    });

    test('replaces the answer when the same question is answered again', () {
      final quiz = buildQuiz();
      var attempt = service.startAttempt(
        attemptId: 'attempt_1',
        quiz: quiz,
        startedAt: startedAt,
      );

      attempt = service.submitAnswer(
        quiz: quiz,
        attempt: attempt,
        questionId: 'q1',
        optionId: 'b',
      );
      attempt = service.submitAnswer(
        quiz: quiz,
        attempt: attempt,
        questionId: 'q1',
        optionId: 'a',
      );

      expect(attempt.answers, hasLength(1));
      expect(attempt.answers.single.selectedOptionId, 'a');
      expect(attempt.correctCount, 1);
    });

    test('rejects an option that does not belong to the question', () {
      final quiz = buildQuiz();
      final attempt = service.startAttempt(
        attemptId: 'attempt_1',
        quiz: quiz,
        startedAt: startedAt,
      );

      expect(
        () => service.submitAnswer(
          quiz: quiz,
          attempt: attempt,
          questionId: 'q1',
          optionId: 'missing',
        ),
        throwsArgumentError,
      );
    });

    test('rejects a question that does not belong to the quiz', () {
      final quiz = buildQuiz();
      final attempt = service.startAttempt(
        attemptId: 'attempt_1',
        quiz: quiz,
        startedAt: startedAt,
      );

      expect(
        () => service.submitAnswer(
          quiz: quiz,
          attempt: attempt,
          questionId: 'q99',
          optionId: 'a',
        ),
        throwsArgumentError,
      );
    });

    test('rejects answers after the attempt was submitted', () {
      final quiz = buildQuiz();
      final submitted = answerAll(quiz, correct: 4);

      expect(
        () => service.submitAnswer(
          quiz: quiz,
          attempt: submitted,
          questionId: 'q1',
          optionId: 'b',
        ),
        throwsStateError,
      );
    });
  });

  group('isTimeUp', () {
    final quiz = buildQuiz();
    final attempt = QuizAttempt(
      id: 'attempt_1',
      quizId: quiz.id,
      startedAt: startedAt,
    );

    bool isUpAfter(Duration passed) =>
        service.isTimeUp(quiz, attempt, startedAt.add(passed));

    test('is false one second before the limit', () {
      expect(isUpAfter(const Duration(minutes: 9, seconds: 59)), isFalse);
    });

    test('is true exactly at the limit', () {
      expect(isUpAfter(const Duration(minutes: 10)), isTrue);
    });

    test('gives the final exam one hour', () {
      final exam = Quiz(
        id: quiz.id,
        type: QuizType.finalExam,
        questions: quiz.questions,
      );

      expect(
        service.isTimeUp(
          exam,
          attempt,
          startedAt.add(const Duration(minutes: 30)),
        ),
        isFalse,
      );
    });

    test('rejects an attempt of another quiz', () {
      expect(
        () => service.isTimeUp(buildQuiz(id: 'quiz_2'), attempt, startedAt),
        throwsArgumentError,
      );
    });
  });

  group('submitQuiz', () {
    test('marks the attempt as submitted with a timestamp', () {
      final quiz = buildQuiz();

      final attempt = answerAll(quiz, correct: 2);

      expect(attempt.isSubmitted, isTrue);
      expect(attempt.submittedAt, submittedAt);
      expect(attempt.answers, hasLength(4));
    });

    test('rejects submission when questions are unanswered', () {
      final quiz = buildQuiz();
      var attempt = service.startAttempt(
        attemptId: 'attempt_1',
        quiz: quiz,
        startedAt: startedAt,
      );
      attempt = service.submitAnswer(
        quiz: quiz,
        attempt: attempt,
        questionId: 'q1',
        optionId: 'a',
      );

      expect(
        () => service.submitQuiz(
          quiz: quiz,
          attempt: attempt,
          submittedAt: startedAt.add(const Duration(minutes: 5)),
        ),
        throwsStateError,
      );
    });

    group('when the time is up', () {
      final quiz = buildQuiz(questionCount: 5);

      QuizAttempt answered(int count) {
        var attempt = service.startAttempt(
          attemptId: 'attempt_1',
          quiz: quiz,
          startedAt: startedAt,
        );
        for (var i = 0; i < count; i++) {
          attempt = service.submitAnswer(
            quiz: quiz,
            attempt: attempt,
            questionId: quiz.questions[i].id,
            optionId: 'a',
          );
        }
        return attempt;
      }

      QuizAttempt submitAfter(QuizAttempt attempt, Duration passed) =>
          service.submitQuiz(
            quiz: quiz,
            attempt: attempt,
            submittedAt: startedAt.add(passed),
          );

      test('submits even when questions are unanswered', () {
        final attempt = submitAfter(answered(2), const Duration(minutes: 10));

        expect(attempt.isSubmitted, isTrue);
        expect(attempt.answers, hasLength(2));
      });

      test('still rejects one second before the limit', () {
        expect(
          () =>
              submitAfter(answered(2), const Duration(minutes: 9, seconds: 59)),
          throwsStateError,
        );
      });

      test('counts unanswered questions as wrong', () {
        final attempt = submitAfter(answered(3), const Duration(minutes: 10));

        expect(service.calculateScore(attempt), 3);
        expect(service.isPassed(quiz, attempt), isFalse);
      });

      test('can still pass when enough answers are correct', () {
        final attempt = submitAfter(answered(4), const Duration(minutes: 10));

        expect(service.isPassed(quiz, attempt), isTrue);
      });

      test('submits an attempt with no answers', () {
        final attempt = submitAfter(answered(0), const Duration(hours: 1));

        expect(attempt.isSubmitted, isTrue);
        expect(service.isPassed(quiz, attempt), isFalse);
      });

      test('still rejects an answer for a question not in the quiz', () {
        final attempt = QuizAttempt(
          id: 'attempt_1',
          quizId: quiz.id,
          startedAt: startedAt,
          answers: const [
            UserAnswer(
              questionId: 'unknown',
              selectedOptionId: 'a',
              isCorrect: true,
            ),
          ],
        );

        expect(
          () => submitAfter(attempt, const Duration(minutes: 10)),
          throwsStateError,
        );
      });
    });

    test('rejects submitting the same attempt twice', () {
      final quiz = buildQuiz();
      final attempt = answerAll(quiz, correct: 4);

      expect(
        () => service.submitQuiz(
          quiz: quiz,
          attempt: attempt,
          submittedAt: submittedAt,
        ),
        throwsStateError,
      );
    });
  });

  group('calculateScore', () {
    test('counts only the correct answers', () {
      final quiz = buildQuiz();
      final attempt = answerAll(quiz, correct: 3);

      expect(service.calculateScore(attempt), 3);
    });
  });

  group('isPassed', () {
    test('passes at exactly the pass percentage', () {
      final quiz = buildQuiz(questionCount: 5);
      final attempt = answerAll(quiz, correct: 4);

      expect(service.isPassed(quiz, attempt), isTrue);
    });

    test('fails below the pass percentage', () {
      final quiz = buildQuiz(questionCount: 4);
      final attempt = answerAll(quiz, correct: 3);

      expect(service.isPassed(quiz, attempt), isFalse);
    });

    test('fails an attempt that was not submitted', () {
      final quiz = buildQuiz();
      final attempt = service.startAttempt(
        attemptId: 'attempt_1',
        quiz: quiz,
        startedAt: startedAt,
      );

      expect(service.isPassed(quiz, attempt), isFalse);
    });

    test('fails a quiz that has no questions', () {
      final quiz = buildQuiz(questionCount: 0);
      final attempt = QuizAttempt(
        id: 'attempt_1',
        quizId: quiz.id,
        startedAt: startedAt,
        submittedAt: submittedAt,
      );

      expect(service.isPassed(quiz, attempt), isFalse);
    });
  });

  group('getLatestAttempt', () {
    test('returns null when there are no attempts', () {
      expect(service.getLatestAttempt(buildQuiz()), isNull);
    });

    test('returns the most recent submitted attempt', () {
      final quiz = buildQuiz();
      var withAttempts = service.recordAttempt(
        quiz,
        answerAll(quiz, correct: 1, attemptId: 'first'),
      );
      withAttempts = service.recordAttempt(
        withAttempts,
        answerAll(withAttempts, correct: 4, attemptId: 'second'),
      );

      expect(service.getLatestAttempt(withAttempts)?.id, 'second');
    });

    test('ignores an attempt that is still in progress', () {
      final quiz = buildQuiz();
      var withAttempts = service.recordAttempt(
        quiz,
        answerAll(quiz, correct: 4, attemptId: 'submitted'),
      );
      withAttempts = service.recordAttempt(
        withAttempts,
        service.startAttempt(
          attemptId: 'in_progress',
          quiz: withAttempts,
          startedAt: startedAt,
        ),
      );

      expect(service.getLatestAttempt(withAttempts)?.id, 'submitted');
    });
  });

  group('getLatestReview', () {
    test('returns no answers when the quiz was never submitted', () {
      expect(service.getLatestReview(buildQuiz()), isEmpty);
    });

    test('returns the answers of the latest attempt in quiz order', () {
      final quiz = buildQuiz(questionCount: 3);
      final first = answerAll(quiz, correct: 0, attemptId: 'first');
      final second = answerAll(quiz, correct: 3, attemptId: 'second');
      final withAttempts = service.recordAttempt(
        service.recordAttempt(quiz, first),
        second,
      );

      final review = service.getLatestReview(withAttempts);

      expect(review.map((a) => a.questionId), ['q1', 'q2', 'q3']);
      expect(review.every((a) => a.isCorrect), isTrue);
    });
  });

  group('recordAttempt', () {
    test('adds the attempt without changing the original quiz', () {
      final quiz = buildQuiz();
      final attempt = answerAll(quiz, correct: 2);

      final updated = service.recordAttempt(quiz, attempt);

      expect(quiz.attempts, isEmpty);
      expect(updated.attempts, [attempt]);
      expect(updated.id, quiz.id);
      expect(updated.questions, quiz.questions);
      expect(updated.type, quiz.type);
    });
  });

  group('validateQuiz', () {
    test('rejects a quiz with no questions', () {
      final quiz = buildQuiz(questionCount: 0);

      expect(() => service.validateQuiz(quiz), throwsArgumentError);
    });

    test('rejects starting an attempt on a quiz with no questions', () {
      expect(
        () => service.startAttempt(
          attemptId: 'attempt_1',
          quiz: buildQuiz(questionCount: 0),
          startedAt: startedAt,
        ),
        throwsArgumentError,
      );
    });

    test('rejects duplicate question ids', () {
      final quiz = Quiz(
        id: 'quiz_1',
        questions: [
          Question(
            id: 'q1',
            text: 'First',
            options: const [AnswerOption(id: 'a', text: 'A')],
            correctOptionId: 'a',
            explanation: 'Because',
          ),
          Question(
            id: 'q1',
            text: 'Second',
            options: const [AnswerOption(id: 'a', text: 'A')],
            correctOptionId: 'a',
            explanation: 'Because',
          ),
        ],
      );

      expect(() => service.validateQuiz(quiz), throwsArgumentError);
    });

    test('rejects a question whose correct option is missing', () {
      final quiz = Quiz(
        id: 'quiz_1',
        questions: [
          Question(
            id: 'q1',
            text: 'Question',
            options: const [AnswerOption(id: 'a', text: 'A')],
            correctOptionId: 'b',
            explanation: 'Because',
          ),
        ],
      );

      expect(() => service.validateQuiz(quiz), throwsArgumentError);
    });

    test('rejects duplicate option ids', () {
      final quiz = Quiz(
        id: 'quiz_1',
        questions: const [
          Question(
            id: 'q1',
            text: 'Question',
            options: [
              AnswerOption(id: 'a', text: 'A'),
              AnswerOption(id: 'a', text: 'B'),
            ],
            correctOptionId: 'a',
            explanation: 'Because',
          ),
        ],
      );

      expect(() => service.validateQuiz(quiz), throwsArgumentError);
    });
  });

  group('attempt of another quiz', () {
    final quiz = buildQuiz();
    final other = buildQuiz(id: 'quiz_2');

    test('is rejected by submitAnswer', () {
      final attempt = service.startAttempt(
        attemptId: 'attempt_1',
        quiz: other,
        startedAt: startedAt,
      );

      expect(
        () => service.submitAnswer(
          quiz: quiz,
          attempt: attempt,
          questionId: 'q1',
          optionId: 'a',
        ),
        throwsArgumentError,
      );
    });

    test('is rejected by submitQuiz', () {
      final attempt = service.startAttempt(
        attemptId: 'attempt_1',
        quiz: other,
        startedAt: startedAt,
      );

      expect(
        () => service.submitQuiz(
          quiz: quiz,
          attempt: attempt,
          submittedAt: submittedAt,
        ),
        throwsArgumentError,
      );
    });

    test('is rejected by isPassed', () {
      final attempt = answerAll(other, correct: 4);

      expect(() => service.isPassed(quiz, attempt), throwsArgumentError);
    });

    test('is rejected by recordAttempt', () {
      final attempt = answerAll(other, correct: 4);

      expect(() => service.recordAttempt(quiz, attempt), throwsArgumentError);
    });
  });

  group('submitted attempts', () {
    test('need an answer for each question of the quiz', () {
      final quiz = buildQuiz(questionCount: 2);
      const answers = [
        UserAnswer(questionId: 'q1', selectedOptionId: 'a', isCorrect: true),
        UserAnswer(questionId: 'q9', selectedOptionId: 'a', isCorrect: true),
      ];

      expect(
        () => service.submitQuiz(
          quiz: quiz,
          attempt: QuizAttempt(
            id: 'attempt_1',
            quizId: quiz.id,
            startedAt: startedAt,
            answers: answers,
          ),
          submittedAt: submittedAt,
        ),
        throwsStateError,
      );
    });

    test('cannot be changed through the answer list', () {
      final attempt = answerAll(buildQuiz(), correct: 4);

      expect(() => attempt.answers.clear(), throwsUnsupportedError);
    });

    test('cannot be recorded twice', () {
      final quiz = buildQuiz();
      final attempt = answerAll(quiz, correct: 4);
      final recorded = service.recordAttempt(quiz, attempt);

      expect(
        () => service.recordAttempt(recorded, attempt),
        throwsArgumentError,
      );
    });
  });
}
