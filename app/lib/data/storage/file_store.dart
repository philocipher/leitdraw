import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class FileStore {
  static Future<String> get _basePath async {
    final dir = await getApplicationDocumentsDirectory();
    final leitdrawDir = Directory('${dir.path}/leitdraw');
    if (!await leitdrawDir.exists()) {
      await leitdrawDir.create(recursive: true);
    }
    return leitdrawDir.path;
  }

  static Future<File> _getFile(String filename) async {
    final base = await _basePath;
    return File('$base/$filename');
  }

  static Future<void> writeJson(
      String filename, Map<String, dynamic> data) async {
    final file = await _getFile(filename);
    final tempFile = File('${file.path}.tmp');

    // Write to temp file
    await tempFile.writeAsString(jsonEncode(data));

    // Atomic rename
    await tempFile.rename(file.path);
  }

  static Future<Map<String, dynamic>?> readJson(String filename) async {
    try {
      final file = await _getFile(filename);
      if (!await file.exists()) return null;

      final contents = await file.readAsString();
      return jsonDecode(contents) as Map<String, dynamic>;
    } catch (e) {
      print('Error reading $filename: $e');
      return null;
    }
  }

  static Future<void> deleteFile(String filename) async {
    try {
      final file = await _getFile(filename);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error deleting $filename: $e');
    }
  }

  static Future<List<String>> listFiles({String? prefix}) async {
    try {
      final base = await _basePath;
      final dir = Directory(base);
      final files = await dir.list().toList();

      final names = files
          .whereType<File>()
          .map((f) => f.path.split(Platform.pathSeparator).last)
          .where((name) => !name.endsWith('.tmp'))
          .toList();

      if (prefix != null) {
        return names.where((name) => name.startsWith(prefix)).toList();
      }
      return names;
    } catch (e) {
      print('Error listing files: $e');
      return [];
    }
  }
}
