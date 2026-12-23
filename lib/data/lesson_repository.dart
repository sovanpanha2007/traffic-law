import 'dart:convert';

import 'package:flutter/services.dart';

import '../model/learning/learning_topic.dart';

// Loads the lesson topics from the bundled json asset.
class LessonRepository {
  Future<List<LearningTopic>> loadTopics() async {
    final text = await rootBundle.loadString('assets/data/lessons.json');
    final json = jsonDecode(text) as Map<String, dynamic>;
    return (json['topics'] as List<dynamic>)
        .map((t) => LearningTopic.fromJson(t as Map<String, dynamic>))
        .toList();
  }
}
