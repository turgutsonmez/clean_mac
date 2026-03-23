import 'dart:io';
import 'package:clean_mac/core/services/disk_info_service.dart';

abstract class LargeFilesLocalDataSource {
  Future<List<Map<String, dynamic>>> findLargeFiles({int minSizeBytes = 104857600});
  Future<bool> deleteFiles(List<String> paths, {bool moveToTrash = true});
}

class LargeFilesLocalDataSourceImpl implements LargeFilesLocalDataSource {
  final DiskInfoService diskInfoService;

  LargeFilesLocalDataSourceImpl({required this.diskInfoService});

  @override
  Future<List<Map<String, dynamic>>> findLargeFiles({int minSizeBytes = 104857600}) {
    final home = Platform.environment['HOME'] ?? '/Users';
    return diskInfoService.findLargeFiles(home, minSizeBytes: minSizeBytes);
  }

  @override
  Future<bool> deleteFiles(List<String> paths, {bool moveToTrash = true}) {
    return diskInfoService.deleteItems(paths, moveToTrash: moveToTrash);
  }
}
