import 'package:flutter/services.dart';

class DiskInfoService {
  static const _channel = MethodChannel('com.cleanmac/disk_info');

  Future<Map<String, dynamic>> getDiskInfo() async {
    try {
      final result = await _channel.invokeMethod('getDiskInfo');
      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      throw Exception('Failed to get disk info: ${e.message}');
    }
  }

  Future<int> getDirectorySize(String path) async {
    try {
      final result = await _channel.invokeMethod('getDirectorySize', {'path': path});
      return result as int;
    } on PlatformException catch (e) {
      throw Exception('Failed to get directory size: ${e.message}');
    }
  }

  Future<List<Map<String, dynamic>>> scanDirectory(String path, {int maxDepth = 3}) async {
    try {
      final result = await _channel.invokeMethod('scanDirectory', {
        'path': path,
        'maxDepth': maxDepth,
      });
      return List<Map<String, dynamic>>.from(
        (result as List).map((e) => Map<String, dynamic>.from(e)),
      );
    } on PlatformException catch (e) {
      throw Exception('Failed to scan directory: ${e.message}');
    }
  }

  Future<List<Map<String, dynamic>>> findLargeFiles(String path, {int minSizeBytes = 104857600}) async {
    try {
      final result = await _channel.invokeMethod('findLargeFiles', {
        'path': path,
        'minSizeBytes': minSizeBytes,
      });
      return List<Map<String, dynamic>>.from(
        (result as List).map((e) => Map<String, dynamic>.from(e)),
      );
    } on PlatformException catch (e) {
      throw Exception('Failed to find large files: ${e.message}');
    }
  }

  Future<bool> deleteItems(List<String> paths, {bool moveToTrash = true}) async {
    try {
      final result = await _channel.invokeMethod('deleteItems', {
        'paths': paths,
        'moveToTrash': moveToTrash,
      });
      return result as bool;
    } on PlatformException catch (e) {
      throw Exception('Failed to delete items: ${e.message}');
    }
  }

  Future<String> expandTildePath(String path) async {
    try {
      final result = await _channel.invokeMethod('expandTildePath', {'path': path});
      return result as String;
    } on PlatformException catch (e) {
      throw Exception('Failed to expand path: ${e.message}');
    }
  }
}
