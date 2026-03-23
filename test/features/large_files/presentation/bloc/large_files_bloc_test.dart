import 'package:bloc_test/bloc_test.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/features/large_files/domain/entities/large_file.dart';
import 'package:clean_mac/features/large_files/domain/repositories/large_files_repository.dart';
import 'package:clean_mac/features/large_files/domain/usecases/find_large_files.dart';
import 'package:clean_mac/features/large_files/presentation/bloc/large_files_bloc.dart';
import 'package:clean_mac/features/large_files/presentation/bloc/large_files_event.dart';
import 'package:clean_mac/features/large_files/presentation/bloc/large_files_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFindLargeFiles extends Mock implements FindLargeFiles {}

class MockLargeFilesRepository extends Mock implements LargeFilesRepository {}

class FakeLargeFilesParams extends Fake implements LargeFilesParams {}

void main() {
  late MockFindLargeFiles mockFindLargeFiles;
  late MockLargeFilesRepository mockRepository;

  const tFile1 = LargeFile(
    name: 'movie.mkv',
    path: '/Users/test/Downloads/movie.mkv',
    sizeInBytes: 524288000,
    modifiedDate: '2025-12-01',
    extension: '.mkv',
  );

  const tFile2 = LargeFile(
    name: 'backup.zip',
    path: '/Users/test/Documents/backup.zip',
    sizeInBytes: 209715200,
    modifiedDate: '2025-11-15',
    extension: '.zip',
  );

  const tFiles = [tFile1, tFile2];

  setUpAll(() {
    registerFallbackValue(FakeLargeFilesParams());
  });

  setUp(() {
    mockFindLargeFiles = MockFindLargeFiles();
    mockRepository = MockLargeFilesRepository();
  });

  LargeFilesBloc buildBloc() => LargeFilesBloc(
        findLargeFiles: mockFindLargeFiles,
        repository: mockRepository,
      );

  group('initial state', () {
    test('should be LargeFilesInitial', () {
      final bloc = buildBloc();
      expect(bloc.state, isA<LargeFilesInitial>());
      bloc.close();
    });
  });

  group('SearchLargeFiles', () {
    blocTest<LargeFilesBloc, LargeFilesState>(
      'emits [LargeFilesSearching, LargeFilesLoaded] on success',
      build: () {
        when(() => mockFindLargeFiles(any()))
            .thenAnswer((_) async => const Right(tFiles));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const SearchLargeFiles(minSizeMB: 100)),
      expect: () => [
        isA<LargeFilesSearching>(),
        isA<LargeFilesLoaded>()
            .having((s) => s.files, 'files', tFiles)
            .having((s) => s.selectedCount, 'selectedCount', 0)
            .having((s) => s.selectedSize, 'selectedSize', 0),
      ],
      verify: (_) {
        verify(() => mockFindLargeFiles(
            const LargeFilesParams(minSizeBytes: 100 * 1024 * 1024))).called(1);
      },
    );

    blocTest<LargeFilesBloc, LargeFilesState>(
      'emits [LargeFilesSearching, LargeFilesLoaded] with empty list when no files found',
      build: () {
        when(() => mockFindLargeFiles(any()))
            .thenAnswer((_) async => const Right([]));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const SearchLargeFiles()),
      expect: () => [
        isA<LargeFilesSearching>(),
        isA<LargeFilesLoaded>()
            .having((s) => s.files, 'files', isEmpty)
            .having((s) => s.selectedCount, 'selectedCount', 0)
            .having((s) => s.selectedSize, 'selectedSize', 0),
      ],
    );

    blocTest<LargeFilesBloc, LargeFilesState>(
      'emits [LargeFilesSearching, LargeFilesError] on failure',
      build: () {
        when(() => mockFindLargeFiles(any()))
            .thenAnswer((_) async => const Left(ScanFailure('Scan failed')));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const SearchLargeFiles()),
      expect: () => [
        isA<LargeFilesSearching>(),
        isA<LargeFilesError>()
            .having((s) => s.message, 'message', 'Scan failed'),
      ],
    );

    blocTest<LargeFilesBloc, LargeFilesState>(
      'passes custom minSizeMB correctly converted to bytes',
      build: () {
        when(() => mockFindLargeFiles(any()))
            .thenAnswer((_) async => const Right(tFiles));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const SearchLargeFiles(minSizeMB: 50)),
      verify: (_) {
        verify(() => mockFindLargeFiles(
            const LargeFilesParams(minSizeBytes: 50 * 1024 * 1024))).called(1);
      },
    );
  });

  group('ToggleFileSelection', () {
    blocTest<LargeFilesBloc, LargeFilesState>(
      'emits LargeFilesLoaded with toggled file when state is LargeFilesLoaded',
      build: () {
        when(() => mockFindLargeFiles(any()))
            .thenAnswer((_) async => const Right(tFiles));
        return buildBloc();
      },
      seed: () => const LargeFilesLoaded(
        files: tFiles,
        selectedCount: 0,
        selectedSize: 0,
      ),
      act: (bloc) => bloc.add(const ToggleFileSelection(0)),
      expect: () => [
        isA<LargeFilesLoaded>()
            .having((s) => s.files[0].isSelected, 'file[0].isSelected', true)
            .having((s) => s.files[1].isSelected, 'file[1].isSelected', false)
            .having((s) => s.selectedCount, 'selectedCount', 1)
            .having((s) => s.selectedSize, 'selectedSize', tFile1.sizeInBytes),
      ],
    );

    blocTest<LargeFilesBloc, LargeFilesState>(
      'toggles file back to unselected',
      build: () => buildBloc(),
      seed: () => LargeFilesLoaded(
        files: [tFile1.copyWith(isSelected: true), tFile2],
        selectedCount: 1,
        selectedSize: tFile1.sizeInBytes,
      ),
      act: (bloc) => bloc.add(const ToggleFileSelection(0)),
      expect: () => [
        isA<LargeFilesLoaded>()
            .having((s) => s.files[0].isSelected, 'file[0].isSelected', false)
            .having((s) => s.selectedCount, 'selectedCount', 0)
            .having((s) => s.selectedSize, 'selectedSize', 0),
      ],
    );

    blocTest<LargeFilesBloc, LargeFilesState>(
      'does nothing when state is not LargeFilesLoaded',
      build: () => buildBloc(),
      act: (bloc) => bloc.add(const ToggleFileSelection(0)),
      expect: () => [],
    );
  });

  group('SelectAllFiles', () {
    blocTest<LargeFilesBloc, LargeFilesState>(
      'emits LargeFilesLoaded with all files selected',
      build: () => buildBloc(),
      seed: () => const LargeFilesLoaded(
        files: tFiles,
        selectedCount: 0,
        selectedSize: 0,
      ),
      act: (bloc) => bloc.add(SelectAllFiles()),
      expect: () => [
        isA<LargeFilesLoaded>()
            .having((s) => s.files.every((f) => f.isSelected), 'all selected', true)
            .having((s) => s.selectedCount, 'selectedCount', 2)
            .having((s) => s.selectedSize, 'selectedSize',
                tFile1.sizeInBytes + tFile2.sizeInBytes),
      ],
    );

    blocTest<LargeFilesBloc, LargeFilesState>(
      'does nothing when state is not LargeFilesLoaded',
      build: () => buildBloc(),
      act: (bloc) => bloc.add(SelectAllFiles()),
      expect: () => [],
    );
  });

  group('DeselectAllFiles', () {
    blocTest<LargeFilesBloc, LargeFilesState>(
      'emits LargeFilesLoaded with all files deselected',
      build: () => buildBloc(),
      seed: () => LargeFilesLoaded(
        files: [
          tFile1.copyWith(isSelected: true),
          tFile2.copyWith(isSelected: true),
        ],
        selectedCount: 2,
        selectedSize: tFile1.sizeInBytes + tFile2.sizeInBytes,
      ),
      act: (bloc) => bloc.add(DeselectAllFiles()),
      expect: () => [
        isA<LargeFilesLoaded>()
            .having((s) => s.files.every((f) => !f.isSelected), 'none selected', true)
            .having((s) => s.selectedCount, 'selectedCount', 0)
            .having((s) => s.selectedSize, 'selectedSize', 0),
      ],
    );

    blocTest<LargeFilesBloc, LargeFilesState>(
      'does nothing when state is not LargeFilesLoaded',
      build: () => buildBloc(),
      act: (bloc) => bloc.add(DeselectAllFiles()),
      expect: () => [],
    );
  });

  group('DeleteSelectedFiles', () {
    blocTest<LargeFilesBloc, LargeFilesState>(
      'emits [LargeFilesDeleting, LargeFilesDeleted] on success',
      build: () {
        when(() => mockRepository.deleteFiles(any(), moveToTrash: any(named: 'moveToTrash')))
            .thenAnswer((_) async => const Right(true));
        return buildBloc();
      },
      seed: () => LargeFilesLoaded(
        files: [
          tFile1.copyWith(isSelected: true),
          tFile2.copyWith(isSelected: true),
        ],
        selectedCount: 2,
        selectedSize: tFile1.sizeInBytes + tFile2.sizeInBytes,
      ),
      act: (bloc) => bloc.add(const DeleteSelectedFiles()),
      expect: () => [
        isA<LargeFilesDeleting>(),
        isA<LargeFilesDeleted>()
            .having((s) => s.freedSpace, 'freedSpace',
                tFile1.sizeInBytes + tFile2.sizeInBytes),
      ],
      verify: (_) {
        verify(() => mockRepository.deleteFiles(
          [tFile1.path, tFile2.path],
          moveToTrash: true,
        )).called(1);
      },
    );

    blocTest<LargeFilesBloc, LargeFilesState>(
      'passes moveToTrash=false when requested',
      build: () {
        when(() => mockRepository.deleteFiles(any(), moveToTrash: any(named: 'moveToTrash')))
            .thenAnswer((_) async => const Right(true));
        return buildBloc();
      },
      seed: () => LargeFilesLoaded(
        files: [tFile1.copyWith(isSelected: true), tFile2],
        selectedCount: 1,
        selectedSize: tFile1.sizeInBytes,
      ),
      act: (bloc) => bloc.add(const DeleteSelectedFiles(moveToTrash: false)),
      verify: (_) {
        verify(() => mockRepository.deleteFiles(
          [tFile1.path],
          moveToTrash: false,
        )).called(1);
      },
    );

    blocTest<LargeFilesBloc, LargeFilesState>(
      'only deletes selected files, not unselected ones',
      build: () {
        when(() => mockRepository.deleteFiles(any(), moveToTrash: any(named: 'moveToTrash')))
            .thenAnswer((_) async => const Right(true));
        return buildBloc();
      },
      seed: () => LargeFilesLoaded(
        files: [tFile1.copyWith(isSelected: true), tFile2],
        selectedCount: 1,
        selectedSize: tFile1.sizeInBytes,
      ),
      act: (bloc) => bloc.add(const DeleteSelectedFiles()),
      expect: () => [
        isA<LargeFilesDeleting>(),
        isA<LargeFilesDeleted>()
            .having((s) => s.freedSpace, 'freedSpace', tFile1.sizeInBytes),
      ],
      verify: (_) {
        verify(() => mockRepository.deleteFiles(
          [tFile1.path],
          moveToTrash: true,
        )).called(1);
      },
    );

    blocTest<LargeFilesBloc, LargeFilesState>(
      'emits [LargeFilesDeleting, LargeFilesError] on failure',
      build: () {
        when(() => mockRepository.deleteFiles(any(), moveToTrash: any(named: 'moveToTrash')))
            .thenAnswer((_) async => const Left(DeleteFailure('Permission denied')));
        return buildBloc();
      },
      seed: () => LargeFilesLoaded(
        files: [tFile1.copyWith(isSelected: true)],
        selectedCount: 1,
        selectedSize: tFile1.sizeInBytes,
      ),
      act: (bloc) => bloc.add(const DeleteSelectedFiles()),
      expect: () => [
        isA<LargeFilesDeleting>(),
        isA<LargeFilesError>()
            .having((s) => s.message, 'message', 'Permission denied'),
      ],
    );

    blocTest<LargeFilesBloc, LargeFilesState>(
      'does nothing when no files are selected',
      build: () => buildBloc(),
      seed: () => const LargeFilesLoaded(
        files: tFiles,
        selectedCount: 0,
        selectedSize: 0,
      ),
      act: (bloc) => bloc.add(const DeleteSelectedFiles()),
      expect: () => [],
    );

    blocTest<LargeFilesBloc, LargeFilesState>(
      'does nothing when state is not LargeFilesLoaded',
      build: () => buildBloc(),
      act: (bloc) => bloc.add(const DeleteSelectedFiles()),
      expect: () => [],
    );
  });
}
