import 'package:dartz/dartz.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/core/usecase/usecase.dart';
import 'package:clean_mac/features/dashboard/domain/entities/disk_info.dart';
import 'package:clean_mac/features/dashboard/domain/repositories/dashboard_repository.dart';

class GetDiskInfo extends UseCase<DiskInfo, NoParams> {
  final DashboardRepository repository;

  GetDiskInfo(this.repository);

  @override
  Future<Either<Failure, DiskInfo>> call(NoParams params) {
    return repository.getDiskInfo();
  }
}
