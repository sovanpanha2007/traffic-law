import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/learning/learning_progress.dart';

// Saves the learner's progress on the phone and reads it back.
class ProgressStore {
  ProgressStore({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'learning_progress';
  static const _version = 1; // raise it when the saved shape changes

  final SharedPreferencesAsync _preferences;

  // Data that cannot be read gives an empty list, so the app always starts.
  Future<List<LearningProgress>> load() async {
    try {
      final text = await _preferences.getString(_key);
      if (text == null) return const [];
      final json = jsonDecode(text) as Map<String, dynamic>;
      if (json['version'] != _version) {
        throw FormatException('Unknown version ${json['version']}');
      }
      return [
        for (final item in json['progress'] as List<dynamic>)
          LearningProgress.fromJson(item as Map<String, dynamic>),
      ];
    } catch (error, stackTrace) {
      debugPrint('Could not load the progress: $error\n$stackTrace');
      return const [];
    }
  }

  // Throws when the phone cannot save; the caller tells the learner.
  Future<void> save(List<LearningProgress> progress) {
    return _preferences.setString(
      _key,
      jsonEncode({
        'version': _version,
        'progress': [for (final item in progress) item.toJson()],
      }),
    );
  }
}
