import 'package:bloc_test/bloc_test.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/features/scanner/domain/entities/scanned_item.dart';
import 'package:clean_mac/features/scanner/domain/usecases/scan_directory.dart';
import 'package:clean_mac/features/scanner/presentation/bloc/scanner_bloc.dart';
import 'package:clean_mac/features/scanner/presentation/bloc/scanner_event.dart';
import 'package:clean_mac/features/scanner/presentation/bloc/scanner_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockScanDirectory extends Mock implements ScanDirectory {}

void main() {
  late ScannerBloc bloc;
  late MockScanDirectory mockScanDirectory;

  const tPath = '/Users/test';
  const tSubPath = '/Users/test/Documents';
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
  const tSubItems = [
    ScannedItem(
      name: 'file.txt',
      path: '/Users/test/Documents/file.txt',
      sizeInBytes: 256,
      isDirectory: false,
    ),
  ];

  setUpAll(() {
    registerFallbackValue(const ScanParams('/'));
  });

  setUp(() {
    mockScanDirectory = MockScanDirectory();
    bloc = ScannerBloc(scanDirectory: mockScanDirectory);
  });

  tearDown(() {
    bloc.close();
  });

  test('initial state should be ScannerInitial', () {
    expect(bloc.state, isA<ScannerInitial>());
  });

  // ---------------------------------------------------------------------------
  // StartScan
  // ---------------------------------------------------------------------------
  group('StartScan', () {
    blocTest<ScannerBloc, ScannerState>(
      'emits [ScannerLoading, ScannerLoaded] on success',
      build: () {
        when(() => mockScanDirectory(any()))
            .thenAnswer((_) async => const Right(tItems));
        return bloc;
      },
      act: (bloc) => bloc.add(const StartScan(tPath)),
      expect: () => [
        isA<ScannerLoading>(),
        isA<ScannerLoaded>()
            .having((s) => s.items, 'items', tItems)
            .having((s) => s.currentPath, 'currentPath', tPath)
            .having((s) => s.pathHistory, 'pathHistory', isEmpty),
      ],
      verify: (_) {
        verify(() => mockScanDirectory(const ScanParams(tPath))).called(1);
      },
    );

    blocTest<ScannerBloc, ScannerState>(
      'emits [ScannerLoading, ScannerError] on failure',
      build: () {
        when(() => mockScanDirectory(any()))
            .thenAnswer((_) async => const Left(ScanFailure('scan error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const StartScan(tPath)),
      expect: () => [
        isA<ScannerLoading>(),
        isA<ScannerError>()
            .having((s) => s.message, 'message', 'scan error'),
      ],
    );

    blocTest<ScannerBloc, ScannerState>(
      'emits ScannerLoaded with empty list when directory is empty',
      build: () {
        when(() => mockScanDirectory(any()))
            .thenAnswer((_) async => const Right(<ScannedItem>[]));
        return bloc;
      },
      act: (bloc) => bloc.add(const StartScan(tPath)),
      expect: () => [
        isA<ScannerLoading>(),
        isA<ScannerLoaded>()
            .having((s) => s.items, 'items', isEmpty)
            .having((s) => s.currentPath, 'currentPath', tPath),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // NavigateToDirectory
  // ---------------------------------------------------------------------------
  group('NavigateToDirectory', () {
    blocTest<ScannerBloc, ScannerState>(
      'emits [ScannerLoading, ScannerLoaded] with updated history when '
      'navigating from a loaded state',
      build: () {
        when(() => mockScanDirectory(any()))
            .thenAnswer((_) async => const Right(tSubItems));
        return bloc;
      },
      seed: () => const ScannerLoaded(
        items: tItems,
        currentPath: tPath,
        pathHistory: [],
      ),
      act: (bloc) => bloc.add(const NavigateToDirectory(tSubPath)),
      expect: () => [
        isA<ScannerLoading>(),
        isA<ScannerLoaded>()
            .having((s) => s.items, 'items', tSubItems)
            .having((s) => s.currentPath, 'currentPath', tSubPath)
            .having((s) => s.pathHistory, 'pathHistory', [tPath]),
      ],
    );

    blocTest<ScannerBloc, ScannerState>(
      'accumulates path history across multiple navigations',
      build: () {
        when(() => mockScanDirectory(any()))
            .thenAnswer((_) async => const Right(tSubItems));
        return bloc;
      },
      seed: () => const ScannerLoaded(
        items: tItems,
        currentPath: tPath,
        pathHistory: ['/'],
      ),
      act: (bloc) => bloc.add(const NavigateToDirectory(tSubPath)),
      expect: () => [
        isA<ScannerLoading>(),
        isA<ScannerLoaded>()
            .having((s) => s.pathHistory, 'pathHistory', ['/', tPath]),
      ],
    );

    blocTest<ScannerBloc, ScannerState>(
      'emits [ScannerLoading, ScannerError] when navigation scan fails',
      build: () {
        when(() => mockScanDirectory(any()))
            .thenAnswer((_) async => const Left(ScanFailure('access denied')));
        return bloc;
      },
      seed: () => const ScannerLoaded(
        items: tItems,
        currentPath: tPath,
        pathHistory: [],
      ),
      act: (bloc) => bloc.add(const NavigateToDirectory(tSubPath)),
      expect: () => [
        isA<ScannerLoading>(),
        isA<ScannerError>()
            .having((s) => s.message, 'message', 'access denied'),
      ],
    );

    blocTest<ScannerBloc, ScannerState>(
      'works from initial state (empty history)',
      build: () {
        when(() => mockScanDirectory(any()))
            .thenAnswer((_) async => const Right(tItems));
        return bloc;
      },
      act: (bloc) => bloc.add(const NavigateToDirectory(tPath)),
      expect: () => [
        isA<ScannerLoading>(),
        isA<ScannerLoaded>()
            .having((s) => s.pathHistory, 'pathHistory', isEmpty),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // NavigateBack
  // ---------------------------------------------------------------------------
  group('NavigateBack', () {
    blocTest<ScannerBloc, ScannerState>(
      'emits [ScannerLoading, ScannerLoaded] going back to previous path',
      build: () {
        when(() => mockScanDirectory(any()))
            .thenAnswer((_) async => const Right(tItems));
        return bloc;
      },
      seed: () => const ScannerLoaded(
        items: tSubItems,
        currentPath: tSubPath,
        pathHistory: [tPath],
      ),
      act: (bloc) => bloc.add(NavigateBack()),
      expect: () => [
        isA<ScannerLoading>(),
        isA<ScannerLoaded>()
            .having((s) => s.items, 'items', tItems)
            .having((s) => s.currentPath, 'currentPath', tPath)
            .having((s) => s.pathHistory, 'pathHistory', isEmpty),
      ],
      verify: (_) {
        verify(() => mockScanDirectory(const ScanParams(tPath))).called(1);
      },
    );

    blocTest<ScannerBloc, ScannerState>(
      'preserves remaining history when going back with deep history',
      build: () {
        when(() => mockScanDirectory(any()))
            .thenAnswer((_) async => const Right(tItems));
        return bloc;
      },
      seed: () => const ScannerLoaded(
        items: tSubItems,
        currentPath: tSubPath,
        pathHistory: ['/', tPath],
      ),
      act: (bloc) => bloc.add(NavigateBack()),
      expect: () => [
        isA<ScannerLoading>(),
        isA<ScannerLoaded>()
            .having((s) => s.currentPath, 'currentPath', tPath)
            .having((s) => s.pathHistory, 'pathHistory', ['/']),
      ],
    );

    blocTest<ScannerBloc, ScannerState>(
      'emits [ScannerLoading, ScannerError] when back scan fails',
      build: () {
        when(() => mockScanDirectory(any())).thenAnswer(
            (_) async => const Left(ScanFailure('read error')));
        return bloc;
      },
      seed: () => const ScannerLoaded(
        items: tSubItems,
        currentPath: tSubPath,
        pathHistory: [tPath],
      ),
      act: (bloc) => bloc.add(NavigateBack()),
      expect: () => [
        isA<ScannerLoading>(),
        isA<ScannerError>()
            .having((s) => s.message, 'message', 'read error'),
      ],
    );

    blocTest<ScannerBloc, ScannerState>(
      'does nothing when history is empty (canGoBack is false)',
      build: () => bloc,
      seed: () => const ScannerLoaded(
        items: tItems,
        currentPath: tPath,
        pathHistory: [],
      ),
      act: (bloc) => bloc.add(NavigateBack()),
      expect: () => <ScannerState>[],
    );

    blocTest<ScannerBloc, ScannerState>(
      'does nothing when state is not ScannerLoaded',
      build: () => bloc,
      act: (bloc) => bloc.add(NavigateBack()),
      expect: () => <ScannerState>[],
    );
  });

  // ---------------------------------------------------------------------------
  // Event equality
  // ---------------------------------------------------------------------------
  group('ScannerEvent equality', () {
    test('StartScan events with same path are equal', () {
      expect(const StartScan('/a'), equals(const StartScan('/a')));
    });

    test('StartScan events with different paths are not equal', () {
      expect(const StartScan('/a'), isNot(equals(const StartScan('/b'))));
    });

    test('NavigateToDirectory events with same path are equal', () {
      expect(
        const NavigateToDirectory('/a'),
        equals(const NavigateToDirectory('/a')),
      );
    });

    test('NavigateBack instances are equal', () {
      expect(NavigateBack(), equals(NavigateBack()));
    });
  });

  // ---------------------------------------------------------------------------
  // State equality
  // ---------------------------------------------------------------------------
  group('ScannerState equality', () {
    test('ScannerLoaded with same props are equal', () {
      const a = ScannerLoaded(items: tItems, currentPath: tPath, pathHistory: []);
      const b = ScannerLoaded(items: tItems, currentPath: tPath, pathHistory: []);
      expect(a, equals(b));
    });

    test('ScannerLoaded with different items are not equal', () {
      const a = ScannerLoaded(items: tItems, currentPath: tPath, pathHistory: []);
      const b = ScannerLoaded(items: tSubItems, currentPath: tPath, pathHistory: []);
      expect(a, isNot(equals(b)));
    });

    test('ScannerError with same message are equal', () {
      expect(const ScannerError('x'), equals(const ScannerError('x')));
    });

    test('canGoBack returns true when history is non-empty', () {
      const state = ScannerLoaded(
        items: tItems,
        currentPath: tPath,
        pathHistory: ['/'],
      );
      expect(state.canGoBack, isTrue);
    });

    test('canGoBack returns false when history is empty', () {
      const state = ScannerLoaded(
        items: tItems,
        currentPath: tPath,
        pathHistory: [],
      );
      expect(state.canGoBack, isFalse);
    });
  });
}
