import 'package:clean_mac/core/services/disk_info_service.dart';

abstract class ScannerLocalDataSource {
  Future<List<Map<String, dynamic>>> scanDirectory(String path);
  Future<bool> deleteItems(List<String> paths, {bool moveToTrash = true});
}

class ScannerLocalDataSourceImpl implements ScannerLocalDataSource {
  final DiskInfoService diskInfoService;

  ScannerLocalDataSourceImpl({required this.diskInfoService});

  @override
  Future<List<Map<String, dynamic>>> scanDirectory(String path) {
    return diskInfoService.scanDirectory(path);
  }

  @override
  Future<bool> deleteItems(List<String> paths, {bool moveToTrash = true}) {
    return diskInfoService.deleteItems(paths, moveToTrash: moveToTrash);
  }
}
