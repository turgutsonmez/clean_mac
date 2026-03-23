import 'package:dartz/dartz.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/features/scanner/data/datasources/scanner_local_datasource.dart';
import 'package:clean_mac/features/scanner/domain/entities/scanned_item.dart';
import 'package:clean_mac/features/scanner/domain/repositories/scanner_repository.dart';

class ScannerRepositoryImpl implements ScannerRepository {
  final ScannerLocalDataSource localDataSource;

  ScannerRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<ScannedItem>>> scanDirectory(String path) async {
    try {
      final results = await localDataSource.scanDirectory(path);
      final items = results.map((r) => ScannedItem(
        name: r['name'] as String,
        path: r['path'] as String,
        sizeInBytes: (r['size'] as num).toInt(),
        isDirectory: r['isDirectory'] as bool,
      )).toList();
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
