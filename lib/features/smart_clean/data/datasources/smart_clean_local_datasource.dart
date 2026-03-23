import 'package:clean_mac/core/services/disk_info_service.dart';
import 'package:clean_mac/core/utils/cleanable_categories.dart';

abstract class SmartCleanLocalDataSource {
  Future<List<Map<String, dynamic>>> scanCategories();
  Future<bool> deleteItems(List<String> paths, {bool moveToTrash = true});
}

class SmartCleanLocalDataSourceImpl implements SmartCleanLocalDataSource {
  final DiskInfoService diskInfoService;

  SmartCleanLocalDataSourceImpl({required this.diskInfoService});

  @override
  Future<List<Map<String, dynamic>>> scanCategories() async {
    final results = <Map<String, dynamic>>[];

    for (final category in CleanableCategories.all) {
      if (category.paths.isEmpty) continue;

      for (final path in category.paths) {
        try {
          final size = await diskInfoService.getDirectorySize(path);
          if (size > 0) {
            // Get sub-items for detailed view
            List<Map<String, dynamic>> subItems = [];
            try {
              subItems = await diskInfoService.scanDirectory(path, maxDepth: 1);
            } catch (_) {}

            results.add({
              'name': category.name,
              'description': category.description,
              'path': path,
              'size': size,
              'riskLevel': category.riskLevel,
              'isSafeToDelete': category.isSafeToDelete,
              'subItems': subItems,
            });
          }
        } catch (_) {
          // Skip inaccessible paths
        }
      }
    }

    results.sort((a, b) => (b['size'] as int).compareTo(a['size'] as int));
    return results;
  }

  @override
  Future<bool> deleteItems(List<String> paths, {bool moveToTrash = true}) {
    return diskInfoService.deleteItems(paths, moveToTrash: moveToTrash);
  }
}
