import 'package:dartz/dartz.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/core/usecase/usecase.dart';
import 'package:clean_mac/features/smart_clean/domain/entities/cleanable_item.dart';
import 'package:clean_mac/features/smart_clean/domain/repositories/smart_clean_repository.dart';

class ScanCleanableItems extends UseCase<List<CleanableItem>, NoParams> {
  final SmartCleanRepository repository;

  ScanCleanableItems(this.repository);

  @override
  Future<Either<Failure, List<CleanableItem>>> call(NoParams params) {
    return repository.scanCleanableItems();
  }
}
