import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/model/learning/lesson_content.dart';

void main() {
  final topicJson = {
    'id': 'chapter-1',
    'title': 'General Provisions',
    'points': [
      {
        'type': 'lesson',
        'id': 'article-1',
        'title': 'Article 1: Purpose',
        'content': {
          'blocks': [
            {'type': 'text', 'text': 'Hello'},
            {'type': 'image', 'imagePath': 'assets/images/a.png'},
          ],
        },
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
    expect(lesson.content.blocks.length, 2);
    expect((lesson.content.blocks[0] as TextBlock).text, 'Hello');
    final image = lesson.content.blocks[1] as ImageBlock;
    expect(image.imagePath, 'assets/images/a.png');
    expect(image.caption, isNull);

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

  test('unknown block type throws ArgumentError', () {
    expect(() => ContentBlock.fromJson({'type': 'video'}), throwsArgumentError);
  });
}
