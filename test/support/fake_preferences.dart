import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Keeps the values in memory instead of on a phone.
class FakePreferences extends Fake implements SharedPreferencesAsync {
  FakePreferences({this.broken = false});

  final values = <String, String>{};
  final bool broken;

  @override
  Future<String?> getString(String key) async {
    if (broken) throw StateError('cannot read');
    return values[key];
  }

  @override
  Future<void> setString(String key, String value) async {
    if (broken) throw StateError('cannot write');
    values[key] = value;
  }
}
