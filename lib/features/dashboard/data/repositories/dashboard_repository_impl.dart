import 'package:dartz/dartz.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/core/l10n/app_localizations.dart';
import 'package:clean_mac/features/dashboard/data/datasources/dashboard_local_datasource.dart';
import 'package:clean_mac/features/dashboard/domain/entities/disk_info.dart';
import 'package:clean_mac/features/dashboard/domain/entities/category_size.dart';
import 'package:clean_mac/features/dashboard/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardLocalDataSource localDataSource;

  DashboardRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, DiskInfo>> getDiskInfo() async {
    try {
      final result = await localDataSource.getDiskInfo();
      final diskInfo = DiskInfo(
        totalSpace: (result['totalSpace'] as num).toInt(),
        freeSpace: (result['freeSpace'] as num).toInt(),
        usedSpace: (result['usedSpace'] as num).toInt(),
        homeDirectory: result['homeDirectory'] as String,
      );
      return Right(diskInfo);
    } catch (e) {
      return Left(DiskAccessFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CategorySize>>> getCategorySizes() async {
    try {
      final categories = <_CategoryDef>[
        _CategoryDef(tr('cat_applications'), '~/Applications'),
        _CategoryDef(tr('cat_desktop'), '~/Desktop'),
        _CategoryDef(tr('cat_documents'), '~/Documents'),
        _CategoryDef(tr('cat_downloads'), '~/Downloads'),
        _CategoryDef(tr('cat_movies'), '~/Movies'),
        _CategoryDef(tr('cat_music'), '~/Music'),
        _CategoryDef(tr('cat_photos'), '~/Pictures'),
        _CategoryDef(tr('cat_caches'), '~/Library/Caches', isCleanable: true),
        _CategoryDef(tr('cat_developer'), '~/Library/Developer', isCleanable: true),
        _CategoryDef(tr('cat_app_support'), '~/Library/Application Support'),
      ];

      final sizes = <CategorySize>[];
      for (final cat in categories) {
        try {
          final size = await localDataSource.getDirectorySize(cat.path);
          if (size > 0) {
            sizes.add(CategorySize(
              name: cat.name,
              path: cat.path,
              sizeInBytes: size,
              isCleanable: cat.isCleanable,
            ));
          }
        } catch (_) {
          // Skip inaccessible directories
        }
      }

      sizes.sort((a, b) => b.sizeInBytes.compareTo(a.sizeInBytes));
      return Right(sizes);
    } catch (e) {
      return Left(ScanFailure(e.toString()));
    }
  }
}

class _CategoryDef {
  final String name;
  final String path;
  final bool isCleanable;

  _CategoryDef(this.name, this.path, {this.isCleanable = false});
}
