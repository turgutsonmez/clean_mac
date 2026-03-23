import 'package:dartz/dartz.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/features/smart_clean/data/datasources/smart_clean_local_datasource.dart';
import 'package:clean_mac/features/smart_clean/domain/entities/cleanable_item.dart';
import 'package:clean_mac/features/smart_clean/domain/repositories/smart_clean_repository.dart';

class SmartCleanRepositoryImpl implements SmartCleanRepository {
  final SmartCleanLocalDataSource localDataSource;

  SmartCleanRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<CleanableItem>>> scanCleanableItems() async {
    try {
      final rawItems = await localDataSource.scanCategories();
      final items = rawItems.map((raw) {
        final subItemsRaw = raw['subItems'] as List<Map<String, dynamic>>? ?? [];
        return CleanableItem(
          name: raw['name'] as String,
          description: raw['description'] as String,
          path: raw['path'] as String,
          sizeInBytes: raw['size'] as int,
          riskLevel: raw['riskLevel'] as String,
          subItems: subItemsRaw.map((sub) => CleanableSubItem(
            name: sub['name'] as String,
            path: sub['path'] as String,
            sizeInBytes: (sub['size'] as num).toInt(),
          )).toList(),
        );
      }).toList();
      return Right(items);
    } catch (e) {
      return Left(ScanFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteItems(List<String> paths, {bool moveToTrash = true}) async {
    try {
      final result = await localDataSource.deleteItems(paths, moveToTrash: moveToTrash);
      return Right(result);
    } catch (e) {
      return Left(DeleteFailure(e.toString()));
    }
  }
}
