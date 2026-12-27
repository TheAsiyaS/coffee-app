import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Keeps API answers on the device, so lists that were opened before still open
/// without internet.
abstract interface class JsonCache {
  Future<CachedJson?> read(String key);
  Future<void> write(String key, Map<String, dynamic> data);
}

class CachedJson {
  const CachedJson(this.data, this.savedAt);

  final Map<String, dynamic> data;
  final DateTime savedAt;

  bool isFresh(Duration maxAge) =>
      DateTime.now().difference(savedAt).abs() < maxAge;
}

class PreferencesJsonCache implements JsonCache {
  PreferencesJsonCache([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _prefix = 'cache.';

  final SharedPreferencesAsync _preferences;

  @override
  Future<CachedJson?> read(String key) async {
    try {
      final text = await _preferences.getString('$_prefix$key');
      if (text == null) return null;
      final entry = jsonDecode(text) as Map<String, dynamic>;
      return CachedJson(
        entry['data'] as Map<String, dynamic>,
        DateTime.fromMillisecondsSinceEpoch(entry['savedAt'] as int),
      );
    } on Object {
      // A damaged entry is the same as no entry.
      return null;
    }
  }

  @override
  Future<void> write(String key, Map<String, dynamic> data) async {
    try {
      final entry = {
        'savedAt': DateTime.now().millisecondsSinceEpoch,
        'data': data,
      };
      await _preferences.setString('$_prefix$key', jsonEncode(entry));
    } on Object {
      // The cache is a bonus. A full disk must not break the screen.
    }
  }
}

/// For tests.
class MemoryJsonCache implements JsonCache {
  final Map<String, CachedJson> entries = {};

  @override
  Future<CachedJson?> read(String key) async => entries[key];

  @override
  Future<void> write(String key, Map<String, dynamic> data) async =>
      entries[key] = CachedJson(data, DateTime.now());
}
