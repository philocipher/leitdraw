// Platform-specific FileStore via conditional import.
// On IO platforms (mobile/desktop), uses the file system.
// On Web, uses SharedPreferences as a simple key-value store.

import 'file_store_io.dart' if (dart.library.html) 'file_store_web.dart'
    as impl;

class FileStore {
  static Future<void> writeJson(String filename, Map<String, dynamic> data) =>
      impl.FileStore.writeJson(filename, data);

  static Future<Map<String, dynamic>?> readJson(String filename) =>
      impl.FileStore.readJson(filename);

  static Future<void> deleteFile(String filename) =>
      impl.FileStore.deleteFile(filename);

  static Future<List<String>> listFiles({String? prefix}) =>
      impl.FileStore.listFiles(prefix: prefix);
}
