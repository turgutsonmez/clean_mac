import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/core/usecase/usecase.dart';
import 'package:clean_mac/features/dashboard/domain/entities/disk_info.dart';
import 'package:clean_mac/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:clean_mac/features/dashboard/domain/usecases/get_disk_info.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late GetDiskInfo usecase;
  late MockDashboardRepository mockRepository;

  setUp(() {
    mockRepository = MockDashboardRepository();
    usecase = GetDiskInfo(mockRepository);
  });

  const tDiskInfo = DiskInfo(
    totalSpace: 500000000000,
    freeSpace: 200000000000,
    usedSpace: 300000000000,
    homeDirectory: '/Users/test',
  );

  test('should get disk info from the repository', () async {
    // arrange
    when(() => mockRepository.getDiskInfo())
        .thenAnswer((_) async => const Right(tDiskInfo));

    // act
    final result = await usecase(NoParams());

    // assert
    expect(result, const Right(tDiskInfo));
    verify(() => mockRepository.getDiskInfo()).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return failure when repository fails', () async {
    // arrange
    const tFailure = DiskAccessFailure('Disk error');
    when(() => mockRepository.getDiskInfo())
        .thenAnswer((_) async => const Left(tFailure));

    // act
    final result = await usecase(NoParams());

    // assert
    expect(result, const Left(tFailure));
    verify(() => mockRepository.getDiskInfo()).called(1);
    verifyNoMoreInteractions(mockRepository);
  });
}
