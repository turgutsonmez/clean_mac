import 'package:dartz/dartz.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/features/large_files/data/datasources/large_files_local_datasource.dart';
import 'package:clean_mac/features/large_files/domain/entities/large_file.dart';
import 'package:clean_mac/features/large_files/domain/repositories/large_files_repository.dart';

class LargeFilesRepositoryImpl implements LargeFilesRepository {
  final LargeFilesLocalDataSource localDataSource;

  LargeFilesRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<LargeFile>>> findLargeFiles({int minSizeBytes = 104857600}) async {
    try {
      final results = await localDataSource.findLargeFiles(minSizeBytes: minSizeBytes);
      final files = results.map((r) => LargeFile(
        name: r['name'] as String,
        path: r['path'] as String,
        sizeInBytes: (r['size'] as num).toInt(),
        modifiedDate: r['modifiedDate'] as String,
        extension: r['extension'] as String,
      )).toList();
      return Right(files);
    } catch (e) {
      return Left(ScanFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteFiles(List<String> paths, {bool moveToTrash = true}) async {
    try {
      final result = await localDataSource.deleteFiles(paths, moveToTrash: moveToTrash);
      return Right(result);
    } catch (e) {
      return Left(DeleteFailure(e.toString()));
    }
  }
}
