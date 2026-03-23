import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/features/scanner/domain/entities/scanned_item.dart';
import 'package:clean_mac/features/scanner/domain/repositories/scanner_repository.dart';
import 'package:clean_mac/features/scanner/domain/usecases/scan_directory.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockScannerRepository extends Mock implements ScannerRepository {}

void main() {
  late ScanDirectory usecase;
  late MockScannerRepository mockRepository;

  setUp(() {
    mockRepository = MockScannerRepository();
    usecase = ScanDirectory(mockRepository);
  });

  const tPath = '/Users/test';
  const tItems = [
    ScannedItem(
      name: 'Documents',
      path: '/Users/test/Documents',
      sizeInBytes: 1024,
      isDirectory: true,
    ),
    ScannedItem(
      name: 'photo.jpg',
      path: '/Users/test/photo.jpg',
      sizeInBytes: 500000,
      isDirectory: false,
    ),
  ];

  group('ScanDirectory', () {
    test('should return list of scanned items on success', () async {
      // arrange
      when(() => mockRepository.scanDirectory(tPath))
          .thenAnswer((_) async => const Right(tItems));

      // act
      final result = await usecase(const ScanParams(tPath));

      // assert
      expect(result, const Right(tItems));
      verify(() => mockRepository.scanDirectory(tPath)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return ScanFailure when repository fails', () async {
      // arrange
      const tFailure = ScanFailure('Directory not found');
      when(() => mockRepository.scanDirectory(tPath))
          .thenAnswer((_) async => const Left(tFailure));

      // act
      final result = await usecase(const ScanParams(tPath));

      // assert
      expect(result, const Left(tFailure));
      verify(() => mockRepository.scanDirectory(tPath)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return empty list when directory has no items', () async {
      // arrange
      when(() => mockRepository.scanDirectory(tPath))
          .thenAnswer((_) async => const Right(<ScannedItem>[]));

      // act
      final result = await usecase(const ScanParams(tPath));

      // assert
      expect(result, const Right(<ScannedItem>[]));
      verify(() => mockRepository.scanDirectory(tPath)).called(1);
    });

    test('should pass the correct path to the repository', () async {
      // arrange
      const differentPath = '/Users/other/Desktop';
      when(() => mockRepository.scanDirectory(differentPath))
          .thenAnswer((_) async => const Right(<ScannedItem>[]));

      // act
      await usecase(const ScanParams(differentPath));

      // assert
      verify(() => mockRepository.scanDirectory(differentPath)).called(1);
    });
  });

  group('ScanParams', () {
    test('should support value equality', () {
      expect(const ScanParams('/a'), equals(const ScanParams('/a')));
    });

    test('should not be equal when paths differ', () {
      expect(const ScanParams('/a'), isNot(equals(const ScanParams('/b'))));
    });

    test('props should contain the path', () {
      expect(const ScanParams('/a').props, equals(['/a']));
    });
  });
}
