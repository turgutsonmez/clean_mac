import 'package:dartz/dartz.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/features/large_files/domain/entities/large_file.dart';

abstract class LargeFilesRepository {
  Future<Either<Failure, List<LargeFile>>> findLargeFiles({int minSizeBytes = 104857600});
  Future<Either<Failure, bool>> deleteFiles(List<String> paths, {bool moveToTrash = true});
}
