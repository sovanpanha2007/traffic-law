import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/quiz/quiz_attempt.dart';

// Saves the learner's quiz attempts on the phone and reads them back.
// The key of the map is the quiz id.
class AttemptStore {
  AttemptStore({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'quiz_attempts';
  static const _version = 1; // raise it when the saved shape changes

  final SharedPreferencesAsync _preferences;

  // Data that cannot be read gives an empty map, so the app always starts.
  Future<Map<String, List<QuizAttempt>>> load() async {
    try {
      final text = await _preferences.getString(_key);
      if (text == null) return const {};
      final json = jsonDecode(text) as Map<String, dynamic>;
      if (json['version'] != _version) {
        throw FormatException('Unknown version ${json['version']}');
      }
      final saved = json['attempts'] as Map<String, dynamic>;
      return {
        for (final quizId in saved.keys)
          quizId: [
            for (final item in saved[quizId] as List<dynamic>)
              QuizAttempt.fromJson(item as Map<String, dynamic>),
          ],
      };
    } catch (error, stackTrace) {
      debugPrint('Could not load the quiz attempts: $error\n$stackTrace');
      return const {};
    }
  }

  // Throws when the phone cannot save; the caller tells the learner.
  Future<void> save(Map<String, List<QuizAttempt>> attempts) {
    return _preferences.setString(
      _key,
      jsonEncode({
        'version': _version,
        'attempts': {
          for (final quizId in attempts.keys)
            quizId: [for (final item in attempts[quizId]!) item.toJson()],
        },
      }),
    );
  }
}
