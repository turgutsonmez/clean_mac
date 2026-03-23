import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/core/usecase/usecase.dart';
import 'package:clean_mac/features/smart_clean/domain/entities/cleanable_item.dart';
import 'package:clean_mac/features/smart_clean/domain/repositories/smart_clean_repository.dart';
import 'package:clean_mac/features/smart_clean/domain/usecases/scan_cleanable_items.dart';

class MockSmartCleanRepository extends Mock implements SmartCleanRepository {}

void main() {
  late ScanCleanableItems usecase;
  late MockSmartCleanRepository mockRepository;

  setUp(() {
    mockRepository = MockSmartCleanRepository();
    usecase = ScanCleanableItems(mockRepository);
  });

  final tItems = [
    const CleanableItem(
      name: 'Caches',
      description: 'App caches',
      path: '/Library/Caches',
      sizeInBytes: 1024,
      riskLevel: 'safe',
    ),
    const CleanableItem(
      name: 'Logs',
      description: 'System logs',
      path: '/Library/Logs',
      sizeInBytes: 512,
      riskLevel: 'moderate',
    ),
  ];

  test('should return list of cleanable items from the repository', () async {
    when(() => mockRepository.scanCleanableItems())
        .thenAnswer((_) async => Right(tItems));

    final result = await usecase(NoParams());

    expect(result, Right(tItems));
    verify(() => mockRepository.scanCleanableItems()).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return failure when repository fails', () async {
    const tFailure = ScanFailure('Scan error');
    when(() => mockRepository.scanCleanableItems())
        .thenAnswer((_) async => const Left(tFailure));

    final result = await usecase(NoParams());

    expect(result, const Left(tFailure));
    verify(() => mockRepository.scanCleanableItems()).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return empty list when no items found', () async {
    when(() => mockRepository.scanCleanableItems())
        .thenAnswer((_) async => const Right([]));

    final result = await usecase(NoParams());

    expect(result, const Right(<CleanableItem>[]));
    verify(() => mockRepository.scanCleanableItems()).called(1);
  });
}
