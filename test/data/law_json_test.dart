import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/model/learning/learning_point.dart';
import 'package:traffic_law/model/learning/learning_topic.dart';
import 'package:traffic_law/model/learning/lesson_content.dart';

void main() {
  final raw = File('assets/data/law.json').readAsStringSync();
  final data = jsonDecode(raw) as Map<String, dynamic>;
  final topics = (data['topics'] as List<dynamic>)
      .map((t) => LearningTopic.fromJson(t as Map<String, dynamic>))
      .toList();
  final points = [for (final t in topics) ...t.points];

  test('law.json has 12 topics', () {
    expect(topics.length, 12);
  });

  test('law.json has lesson points article-1..article-92 in order', () {
    expect(points.every((p) => p is LessonPoint), isTrue);
    expect(
      [for (final p in points) p.id],
      [for (var i = 1; i <= 92; i++) 'article-$i'],
    );
  });

  test('each point title is "Article N: <title>" with a non-empty title', () {
    for (var i = 0; i < points.length; i++) {
      final prefix = 'Article ${i + 1}: ';
      expect(points[i].title.startsWith(prefix), isTrue);
      expect(points[i].title.length, greaterThan(prefix.length));
    }
  });

  test('each lesson has a text block with non-empty text', () {
    for (final p in points) {
      final blocks = (p as LessonPoint).content.blocks;
      final texts = blocks.whereType<TextBlock>();
      expect(texts, isNotEmpty);
      expect(texts.first.text, isNotEmpty);
    }
  });

  test('law.json contains no Khmer characters', () {
    expect(RegExp(r'[\u1780-\u17FF]').hasMatch(raw), isFalse);
  });
}
