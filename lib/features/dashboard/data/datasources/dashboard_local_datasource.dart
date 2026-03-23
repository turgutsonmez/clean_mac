import 'package:clean_mac/core/services/disk_info_service.dart';

abstract class DashboardLocalDataSource {
  Future<Map<String, dynamic>> getDiskInfo();
  Future<int> getDirectorySize(String path);
}

class DashboardLocalDataSourceImpl implements DashboardLocalDataSource {
  final DiskInfoService diskInfoService;

  DashboardLocalDataSourceImpl({required this.diskInfoService});

  @override
  Future<Map<String, dynamic>> getDiskInfo() {
    return diskInfoService.getDiskInfo();
  }

  @override
  Future<int> getDirectorySize(String path) {
    return diskInfoService.getDirectorySize(path);
  }
}
