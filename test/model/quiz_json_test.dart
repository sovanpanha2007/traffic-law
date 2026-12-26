import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/quiz/quiz.dart';

void main() {
  test('Quiz.fromJson maps fields, optional fields and type', () {
    final quiz = Quiz.fromJson({
      'id': 'quiz_1',
      'type': 'finalExam',
      'imagePath': 'assets/badge/quiz_1.png',
      'questions': [
        {
          'id': 'q1',
          'text': 'Question 1',
          'options': [
            {'id': 'a', 'text': 'A'},
            {'id': 'b', 'text': 'B'},
          ],
          'correctOptionId': 'a',
          'explanation': 'Explanation 1',
        },
        {
          'id': 'q2',
          'text': 'Question 2',
          'imagePath': 'assets/images/q2.png',
          'options': [
            {'id': 'a', 'text': 'A', 'imagePath': 'assets/images/a.png'},
            {'id': 'b', 'text': 'B'},
          ],
          'correctOptionId': 'b',
          'explanation': 'Explanation 2',
          'lessonPointId': 'point_1',
        },
      ],
    });

    expect(quiz.id, 'quiz_1');
    expect(quiz.type, QuizType.finalExam);
    expect(quiz.imagePath, 'assets/badge/quiz_1.png');
    expect(quiz.attempts, isEmpty);
    expect(quiz.questions.length, 2);

    final q1 = quiz.questions[0];
    expect(q1.text, 'Question 1');
    expect(q1.imagePath, isNull);
    expect(q1.lessonPointId, isNull);
    expect(q1.options.length, 2);
    expect(q1.correctOptionId, 'a');

    final q2 = quiz.questions[1];
    expect(q2.imagePath, 'assets/images/q2.png');
    expect(q2.lessonPointId, 'point_1');
    expect(q2.options[0].imagePath, 'assets/images/a.png');
    expect(q2.explanation, 'Explanation 2');
  });

  test('Quiz.fromJson defaults type to topic, no picture', () {
    final quiz = Quiz.fromJson({'id': 'quiz_1', 'questions': []});

    expect(quiz.type, QuizType.topic);
    expect(quiz.imagePath, isNull);
  });
}
