import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/core/usecase/usecase.dart';
import 'package:clean_mac/features/scanner/domain/entities/scanned_item.dart';
import 'package:clean_mac/features/scanner/domain/repositories/scanner_repository.dart';

class ScanDirectory extends UseCase<List<ScannedItem>, ScanParams> {
  final ScannerRepository repository;

  ScanDirectory(this.repository);

  @override
  Future<Either<Failure, List<ScannedItem>>> call(ScanParams params) {
    return repository.scanDirectory(params.path);
  }
}

class ScanParams extends Equatable {
  final String path;
  const ScanParams(this.path);

  @override
  List<Object> get props => [path];
}
