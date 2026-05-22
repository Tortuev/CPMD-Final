import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalCacheService {
  static const _boxName = 'ai_studyhub_cache';
  late final Box<String> _box;
  late final SharedPreferences _preferences;

  Future<void> initialize() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
    _preferences = await SharedPreferences.getInstance();
  }

  Future<void> saveList(String key, List<Map<String, dynamic>> value) async {
    await _box.put(key, jsonEncode(value));
  }

  List<Map<String, dynamic>> readList(String key) {
    final raw = _box.get(key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> saveMap(String key, Map<String, dynamic> value) async {
    await _box.put(key, jsonEncode(value));
  }

  Map<String, dynamic>? readMap(String key) {
    final raw = _box.get(key);
    if (raw == null || raw.isEmpty) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  bool getBool(String key, {bool fallback = false}) {
    return _preferences.getBool(key) ?? fallback;
  }

  Future<void> setBool(String key, bool value) {
    return _preferences.setBool(key, value);
  }

  String getString(String key, {String fallback = ''}) {
    return _preferences.getString(key) ?? fallback;
  }

  Future<void> setString(String key, String value) {
    return _preferences.setString(key, value);
  }

  Future<void> clearSession() async {
    await _box.delete('current_user');
  }
}
