import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/learning_point.dart';
import 'package:traffic_law/model/learning_progress.dart';
import 'package:traffic_law/model/learning_topic.dart';
import 'package:traffic_law/model/lesson_content.dart';
import 'package:traffic_law/model/localized_text.dart';
import 'package:traffic_law/service/roadmap_service.dart';

void main() {
  final service = RoadmapService();
  final completedAt = DateTime(2026, 12, 8, 10);

  LessonPoint lesson(String id, {String topicId = 'topic_1'}) => LessonPoint(
    id: id,
    topicId: topicId,
    title: LocalizedText(en: 'Lesson $id'),
    content: const LessonContent(
      blocks: [TextBlock(text: LocalizedText(en: 'Body'))],
    ),
  );

  LearningTopic buildTopic() => LearningTopic(
    id: 'topic_1',
    title: LocalizedText(en: 'Traffic Signs'),
    points: [lesson('p1'), lesson('p2'), lesson('p3')],
  );

  LearningProgress done(String pointId) => LearningProgress(
    pointId: pointId,
    topicId: 'topic_1',
    completedAt: completedAt,
  );

  group('isAvailable', () {
    test('makes the first point available with no progress', () {
      final topic = buildTopic();

      expect(service.isAvailable(topic, topic.points.first, const []), isTrue);
    });

    test('locks the next point while the previous one is not completed', () {
      final topic = buildTopic();

      expect(service.isAvailable(topic, topic.points[1], const []), isFalse);
      expect(service.isAvailable(topic, topic.points[2], const []), isFalse);
    });

    test('unlocks the next point after the previous one is completed', () {
      final topic = buildTopic();
      final progress = [done('p1')];

      expect(service.isAvailable(topic, topic.points[1], progress), isTrue);
      expect(service.isAvailable(topic, topic.points[2], progress), isFalse);
    });

    test('keeps a completed point available', () {
      final topic = buildTopic();
      final progress = [done('p1')];

      expect(service.isAvailable(topic, topic.points[0], progress), isTrue);
    });

    test('keeps a completed point available after a gap', () {
      final topic = buildTopic();

      expect(service.isAvailable(topic, topic.points[1], [done('p2')]), isTrue);
    });

    test('rejects a point that belongs to another topic', () {
      final topic = buildTopic();

      expect(
        () => service.isAvailable(
          topic,
          lesson('other', topicId: 'topic_2'),
          const [],
        ),
        throwsArgumentError,
      );
    });
  });

  group('nextAvailablePoint', () {
    test('returns the first point when nothing is completed', () {
      final topic = buildTopic();

      expect(service.nextAvailablePoint(topic, const [])?.id, 'p1');
    });

    test('skips completed points', () {
      final topic = buildTopic();
      final progress = [done('p1'), done('p2')];

      expect(service.nextAvailablePoint(topic, progress)?.id, 'p3');
    });

    test('returns null when every point is completed', () {
      final topic = buildTopic();
      final progress = [done('p1'), done('p2'), done('p3')];

      expect(service.nextAvailablePoint(topic, progress), isNull);
    });
  });

  group('completedCount', () {
    test('counts only the completed points of the topic', () {
      final topic = buildTopic();
      final progress = [
        done('p1'),
        LearningProgress(
          pointId: 'other',
          topicId: 'topic_2',
          completedAt: completedAt,
        ),
      ];

      expect(service.completedCount(topic, progress), 1);
    });
  });
}
