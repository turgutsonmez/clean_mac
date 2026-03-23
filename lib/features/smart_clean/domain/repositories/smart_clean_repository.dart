import 'package:dartz/dartz.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/features/smart_clean/domain/entities/cleanable_item.dart';

abstract class SmartCleanRepository {
  Future<Either<Failure, List<CleanableItem>>> scanCleanableItems();
  Future<Either<Failure, bool>> deleteItems(List<String> paths, {bool moveToTrash = true});
}
