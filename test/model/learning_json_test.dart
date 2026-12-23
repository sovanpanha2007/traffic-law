import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';

void main() {
  final topicJson = {
    'id': 'chapter-1',
    'title': 'General Provisions',
    'points': [
      {
        'type': 'lesson',
        'id': 'article-1',
        'title': 'Article 1: Purpose',
        'cards': [
          {
            'id': 'article-1-1',
            'title': 'Purpose',
            'body': 'Hello',
            'article': 'Article 1',
          },
          {
            'id': 'article-1-2',
            'title': 'Sign',
            'body': 'A sign',
            'imagePath': 'assets/images/a.png',
            'article': 'Article 1',
          },
        ],
      },
      {
        'type': 'quiz',
        'id': 'quiz-1',
        'title': 'Quiz 1',
        'quiz': {
          'id': 'q1',
          'questions': [
            {
              'id': 'q1-1',
              'text': 'Question?',
              'options': [
                {'id': 'a', 'text': 'A'},
                {'id': 'b', 'text': 'B'},
              ],
              'correctOptionId': 'a',
              'explanation': 'Because',
            },
          ],
        },
      },
    ],
  };

  test('LearningTopic.fromJson reads a lesson point and a quiz point', () {
    final topic = LearningTopic.fromJson(topicJson);
    expect(topic.id, 'chapter-1');
    expect(topic.title, 'General Provisions');
    expect(topic.iconPath, isNull);
    expect(topic.points.length, 2);

    final lesson = topic.points[0] as LessonPoint;
    expect(lesson.id, 'article-1');
    expect(lesson.cards.length, 2);
    expect(lesson.cards[0].id, 'article-1-1');
    expect(lesson.cards[0].body, 'Hello');
    expect(lesson.cards[0].article, 'Article 1');
    expect(lesson.cards[0].imagePath, isNull);
    expect(lesson.cards[1].imagePath, 'assets/images/a.png');

    final quizPoint = topic.points[1] as QuizPoint;
    expect(quizPoint.title, 'Quiz 1');
    expect(quizPoint.quiz.questions.length, 1);
  });

  test('unknown point type throws ArgumentError', () {
    expect(
      () => LearningPoint.fromJson({'type': 'video', 'id': 'x', 'title': 'x'}),
      throwsArgumentError,
    );
  });
}
