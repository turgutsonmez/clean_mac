import 'package:bloc_test/bloc_test.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/core/usecase/usecase.dart';
import 'package:clean_mac/features/dashboard/domain/entities/category_size.dart';
import 'package:clean_mac/features/dashboard/domain/entities/disk_info.dart';
import 'package:clean_mac/features/dashboard/domain/usecases/get_category_sizes.dart';
import 'package:clean_mac/features/dashboard/domain/usecases/get_disk_info.dart';
import 'package:clean_mac/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:clean_mac/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:clean_mac/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetDiskInfo extends Mock implements GetDiskInfo {}

class MockGetCategorySizes extends Mock implements GetCategorySizes {}

class FakeNoParams extends Fake implements NoParams {}

void main() {
  late DashboardBloc bloc;
  late MockGetDiskInfo mockGetDiskInfo;
  late MockGetCategorySizes mockGetCategorySizes;

  setUpAll(() {
    registerFallbackValue(FakeNoParams());
  });

  setUp(() {
    mockGetDiskInfo = MockGetDiskInfo();
    mockGetCategorySizes = MockGetCategorySizes();
    bloc = DashboardBloc(
      getDiskInfo: mockGetDiskInfo,
      getCategorySizes: mockGetCategorySizes,
    );
  });

  tearDown(() {
    bloc.close();
  });

  const tDiskInfo = DiskInfo(
    totalSpace: 500000000000,
    freeSpace: 200000000000,
    usedSpace: 300000000000,
    homeDirectory: '/Users/test',
  );

  const tCategorySizes = [
    CategorySize(
      name: 'Downloads',
      path: '~/Downloads',
      sizeInBytes: 5000000000,
    ),
    CategorySize(
      name: 'Caches',
      path: '~/Library/Caches',
      sizeInBytes: 3000000000,
      isCleanable: true,
    ),
  ];

  test('initial state should be DashboardInitial', () {
    expect(bloc.state, isA<DashboardInitial>());
  });

  group('LoadDashboard', () {
    blocTest<DashboardBloc, DashboardState>(
      'emits [DashboardLoading, DashboardLoaded] when both usecases succeed',
      build: () {
        when(() => mockGetDiskInfo(any()))
            .thenAnswer((_) async => const Right(tDiskInfo));
        when(() => mockGetCategorySizes(any()))
            .thenAnswer((_) async => const Right(tCategorySizes));
        return bloc;
      },
      act: (bloc) => bloc.add(LoadDashboard()),
      expect: () => [
        isA<DashboardLoading>(),
        isA<DashboardLoaded>()
            .having((s) => s.diskInfo, 'diskInfo', tDiskInfo)
            .having(
                (s) => s.categorySizes, 'categorySizes', tCategorySizes),
      ],
      verify: (_) {
        verify(() => mockGetDiskInfo(any())).called(1);
        verify(() => mockGetCategorySizes(any())).called(1);
      },
    );

    blocTest<DashboardBloc, DashboardState>(
      'emits [DashboardLoading, DashboardError] when getDiskInfo fails',
      build: () {
        when(() => mockGetDiskInfo(any()))
            .thenAnswer((_) async => const Left(DiskAccessFailure('Disk error')));
        return bloc;
      },
      act: (bloc) => bloc.add(LoadDashboard()),
      expect: () => [
        isA<DashboardLoading>(),
        isA<DashboardError>()
            .having((s) => s.message, 'message', 'Disk error'),
      ],
      verify: (_) {
        verify(() => mockGetDiskInfo(any())).called(1);
        verifyNever(() => mockGetCategorySizes(any()));
      },
    );

    blocTest<DashboardBloc, DashboardState>(
      'emits [DashboardLoading, DashboardError] when getCategorySizes fails',
      build: () {
        when(() => mockGetDiskInfo(any()))
            .thenAnswer((_) async => const Right(tDiskInfo));
        when(() => mockGetCategorySizes(any()))
            .thenAnswer((_) async => const Left(ScanFailure('Scan error')));
        return bloc;
      },
      act: (bloc) => bloc.add(LoadDashboard()),
      expect: () => [
        isA<DashboardLoading>(),
        isA<DashboardError>()
            .having((s) => s.message, 'message', 'Scan error'),
      ],
    );
  });

  group('RefreshDashboard', () {
    blocTest<DashboardBloc, DashboardState>(
      'emits [DashboardLoading, DashboardLoaded] when refresh succeeds',
      build: () {
        when(() => mockGetDiskInfo(any()))
            .thenAnswer((_) async => const Right(tDiskInfo));
        when(() => mockGetCategorySizes(any()))
            .thenAnswer((_) async => const Right(tCategorySizes));
        return bloc;
      },
      act: (bloc) => bloc.add(RefreshDashboard()),
      expect: () => [
        isA<DashboardLoading>(),
        isA<DashboardLoaded>()
            .having((s) => s.diskInfo, 'diskInfo', tDiskInfo)
            .having(
                (s) => s.categorySizes, 'categorySizes', tCategorySizes),
      ],
    );

    blocTest<DashboardBloc, DashboardState>(
      'emits [DashboardLoading, DashboardError] when refresh fails on disk info',
      build: () {
        when(() => mockGetDiskInfo(any()))
            .thenAnswer((_) async => const Left(DiskAccessFailure('Refresh failed')));
        return bloc;
      },
      act: (bloc) => bloc.add(RefreshDashboard()),
      expect: () => [
        isA<DashboardLoading>(),
        isA<DashboardError>()
            .having((s) => s.message, 'message', 'Refresh failed'),
      ],
    );

    blocTest<DashboardBloc, DashboardState>(
      'emits [DashboardLoading, DashboardError] when refresh fails on categories',
      build: () {
        when(() => mockGetDiskInfo(any()))
            .thenAnswer((_) async => const Right(tDiskInfo));
        when(() => mockGetCategorySizes(any()))
            .thenAnswer((_) async => const Left(ScanFailure('Category scan failed')));
        return bloc;
      },
      act: (bloc) => bloc.add(RefreshDashboard()),
      expect: () => [
        isA<DashboardLoading>(),
        isA<DashboardError>()
            .having((s) => s.message, 'message', 'Category scan failed'),
      ],
    );
  });
}
