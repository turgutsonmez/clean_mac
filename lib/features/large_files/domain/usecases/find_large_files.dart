import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/core/usecase/usecase.dart';
import 'package:clean_mac/features/large_files/domain/entities/large_file.dart';
import 'package:clean_mac/features/large_files/domain/repositories/large_files_repository.dart';

class FindLargeFiles extends UseCase<List<LargeFile>, LargeFilesParams> {
  final LargeFilesRepository repository;

  FindLargeFiles(this.repository);

  @override
  Future<Either<Failure, List<LargeFile>>> call(LargeFilesParams params) {
    return repository.findLargeFiles(minSizeBytes: params.minSizeBytes);
  }
}

class LargeFilesParams extends Equatable {
  final int minSizeBytes;
  const LargeFilesParams({this.minSizeBytes = 104857600}); // 100MB default

  @override
  List<Object> get props => [minSizeBytes];
}
