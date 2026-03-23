import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/core/usecase/usecase.dart';
import 'package:clean_mac/features/dashboard/domain/entities/category_size.dart';
import 'package:clean_mac/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:clean_mac/features/dashboard/domain/usecases/get_category_sizes.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late GetCategorySizes usecase;
  late MockDashboardRepository mockRepository;

  setUp(() {
    mockRepository = MockDashboardRepository();
    usecase = GetCategorySizes(mockRepository);
  });

  final tCategorySizes = [
    const CategorySize(
      name: 'Downloads',
      path: '~/Downloads',
      sizeInBytes: 5000000000,
      isCleanable: false,
    ),
    const CategorySize(
      name: 'Caches',
      path: '~/Library/Caches',
      sizeInBytes: 3000000000,
      isCleanable: true,
    ),
    const CategorySize(
      name: 'Documents',
      path: '~/Documents',
      sizeInBytes: 1000000000,
      isCleanable: false,
    ),
  ];

  test('should get category sizes from the repository', () async {
    // arrange
    when(() => mockRepository.getCategorySizes())
        .thenAnswer((_) async => Right(tCategorySizes));

    // act
    final result = await usecase(NoParams());

    // assert
    expect(result, Right(tCategorySizes));
    verify(() => mockRepository.getCategorySizes()).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return failure when repository fails', () async {
    // arrange
    const tFailure = ScanFailure('Scan error');
    when(() => mockRepository.getCategorySizes())
        .thenAnswer((_) async => const Left(tFailure));

    // act
    final result = await usecase(NoParams());

    // assert
    expect(result, const Left(tFailure));
    verify(() => mockRepository.getCategorySizes()).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return empty list when no categories have data', () async {
    // arrange
    when(() => mockRepository.getCategorySizes())
        .thenAnswer((_) async => const Right([]));

    // act
    final result = await usecase(NoParams());

    // assert
    expect(result, const Right(<CategorySize>[]));
    verify(() => mockRepository.getCategorySizes()).called(1);
  });
}
