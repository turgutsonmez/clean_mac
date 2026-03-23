import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/features/large_files/domain/entities/large_file.dart';
import 'package:clean_mac/features/large_files/domain/repositories/large_files_repository.dart';
import 'package:clean_mac/features/large_files/domain/usecases/find_large_files.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLargeFilesRepository extends Mock implements LargeFilesRepository {}

void main() {
  late FindLargeFiles usecase;
  late MockLargeFilesRepository mockRepository;

  setUp(() {
    mockRepository = MockLargeFilesRepository();
    usecase = FindLargeFiles(mockRepository);
  });

  const tFiles = [
    LargeFile(
      name: 'movie.mkv',
      path: '/Users/test/Downloads/movie.mkv',
      sizeInBytes: 524288000,
      modifiedDate: '2025-12-01',
      extension: '.mkv',
    ),
    LargeFile(
      name: 'backup.zip',
      path: '/Users/test/Documents/backup.zip',
      sizeInBytes: 209715200,
      modifiedDate: '2025-11-15',
      extension: '.zip',
    ),
  ];

  group('FindLargeFiles', () {
    test('should return list of large files from the repository on success', () async {
      // arrange
      when(() => mockRepository.findLargeFiles(minSizeBytes: any(named: 'minSizeBytes')))
          .thenAnswer((_) async => const Right(tFiles));

      // act
      final result = await usecase(const LargeFilesParams(minSizeBytes: 104857600));

      // assert
      expect(result, const Right(tFiles));
      verify(() => mockRepository.findLargeFiles(minSizeBytes: 104857600)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should pass the correct minSizeBytes to the repository', () async {
      // arrange
      when(() => mockRepository.findLargeFiles(minSizeBytes: any(named: 'minSizeBytes')))
          .thenAnswer((_) async => const Right(tFiles));

      // act
      const customSize = 52428800; // 50MB
      await usecase(const LargeFilesParams(minSizeBytes: customSize));

      // assert
      verify(() => mockRepository.findLargeFiles(minSizeBytes: customSize)).called(1);
    });

    test('should return ScanFailure when the repository fails', () async {
      // arrange
      const tFailure = ScanFailure('Disk read error');
      when(() => mockRepository.findLargeFiles(minSizeBytes: any(named: 'minSizeBytes')))
          .thenAnswer((_) async => const Left(tFailure));

      // act
      final result = await usecase(const LargeFilesParams());

      // assert
      expect(result, const Left(tFailure));
      verify(() => mockRepository.findLargeFiles(minSizeBytes: 104857600)).called(1);
    });
  });

  group('LargeFilesParams', () {
    test('should have default minSizeBytes of 100MB', () {
      const params = LargeFilesParams();
      expect(params.minSizeBytes, 104857600);
    });

    test('should support value equality', () {
      const params1 = LargeFilesParams(minSizeBytes: 500);
      const params2 = LargeFilesParams(minSizeBytes: 500);
      expect(params1, equals(params2));
    });

    test('should not be equal with different minSizeBytes', () {
      const params1 = LargeFilesParams(minSizeBytes: 500);
      const params2 = LargeFilesParams(minSizeBytes: 1000);
      expect(params1, isNot(equals(params2)));
    });

    test('props should contain minSizeBytes', () {
      const params = LargeFilesParams(minSizeBytes: 42);
      expect(params.props, [42]);
    });
  });
}
