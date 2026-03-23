import 'package:dartz/dartz.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/features/scanner/domain/entities/scanned_item.dart';

abstract class ScannerRepository {
  Future<Either<Failure, List<ScannedItem>>> scanDirectory(String path);
  Future<Either<Failure, bool>> deleteItems(List<String> paths, {bool moveToTrash = true});
}
