import 'package:dartz/dartz.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/features/dashboard/domain/entities/disk_info.dart';
import 'package:clean_mac/features/dashboard/domain/entities/category_size.dart';

abstract class DashboardRepository {
  Future<Either<Failure, DiskInfo>> getDiskInfo();
  Future<Either<Failure, List<CategorySize>>> getCategorySizes();
}
