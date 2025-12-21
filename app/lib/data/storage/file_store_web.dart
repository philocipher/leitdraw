import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FileStore {
  static const String _prefix = 'leitdraw/';
  static const String _indexKey = '${_prefix}_index';

  static Future<Set<String>> _getIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_indexKey);
    if (raw == null) return <String>{};
    final list = (jsonDecode(raw) as List).cast<String>();
    return list.toSet();
  }

  static Future<void> _saveIndex(Set<String> index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_indexKey, jsonEncode(index.toList()));
  }

  static Future<void> writeJson(
      String filename, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_prefix$filename';
    await prefs.setString(key, jsonEncode(data));

    final index = await _getIndex();
    index.add(filename);
    await _saveIndex(index);
  }

  static Future<Map<String, dynamic>?> readJson(String filename) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_prefix$filename';
    final raw = prefs.getString(key);
    return raw != null ? jsonDecode(raw) as Map<String, dynamic> : null;
  }

  static Future<void> deleteFile(String filename) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_prefix$filename';
    await prefs.remove(key);

    final index = await _getIndex();
    index.remove(filename);
    await _saveIndex(index);
  }

  static Future<List<String>> listFiles({String? prefix}) async {
    final index = await _getIndex();
    final names = index.toList();
    if (prefix != null) {
      return names.where((name) => name.startsWith(prefix)).toList();
    }
    return names;
  }
}
