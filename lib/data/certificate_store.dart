import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/achievement/certificate.dart';

// Saves the learner's certificate on the phone and reads it back.
class CertificateStore {
  CertificateStore({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'certificate';
  static const _version = 1; // raise it when the saved shape changes

  final SharedPreferencesAsync _preferences;

  // null = not earned yet. Data that cannot be read gives null too, so the
  // app always starts.
  Future<Certificate?> load() async {
    try {
      final text = await _preferences.getString(_key);
      if (text == null) return null;
      final json = jsonDecode(text) as Map<String, dynamic>;
      if (json['version'] != _version) {
        throw FormatException('Unknown version ${json['version']}');
      }
      return Certificate.fromJson(json['certificate'] as Map<String, dynamic>);
    } catch (error, stackTrace) {
      debugPrint('Could not load the certificate: $error\n$stackTrace');
      return null;
    }
  }

  // Throws when the phone cannot save; the caller tells the learner.
  Future<void> save(Certificate certificate) {
    return _preferences.setString(
      _key,
      jsonEncode({'version': _version, 'certificate': certificate.toJson()}),
    );
  }
}
