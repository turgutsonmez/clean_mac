import 'package:dartz/dartz.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/core/usecase/usecase.dart';
import 'package:clean_mac/features/dashboard/domain/entities/category_size.dart';
import 'package:clean_mac/features/dashboard/domain/repositories/dashboard_repository.dart';

class GetCategorySizes extends UseCase<List<CategorySize>, NoParams> {
  final DashboardRepository repository;

  GetCategorySizes(this.repository);

  @override
  Future<Either<Failure, List<CategorySize>>> call(NoParams params) {
    return repository.getCategorySizes();
  }
}
