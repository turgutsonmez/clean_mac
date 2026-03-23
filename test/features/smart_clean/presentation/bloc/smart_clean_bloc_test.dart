import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:clean_mac/core/error/failures.dart';
import 'package:clean_mac/core/usecase/usecase.dart';
import 'package:clean_mac/features/smart_clean/domain/entities/cleanable_item.dart';
import 'package:clean_mac/features/smart_clean/domain/usecases/delete_selected_items.dart';
import 'package:clean_mac/features/smart_clean/domain/usecases/scan_cleanable_items.dart';
import 'package:clean_mac/features/smart_clean/presentation/bloc/smart_clean_bloc.dart';
import 'package:clean_mac/features/smart_clean/presentation/bloc/smart_clean_event.dart';
import 'package:clean_mac/features/smart_clean/presentation/bloc/smart_clean_state.dart';

class MockScanCleanableItems extends Mock implements ScanCleanableItems {}

class MockDeleteSelectedItems extends Mock implements DeleteSelectedItems {}

class FakeNoParams extends Fake implements NoParams {}

class FakeDeleteParams extends Fake implements DeleteParams {}

void main() {
  late MockScanCleanableItems mockScan;
  late MockDeleteSelectedItems mockDelete;

  setUpAll(() {
    registerFallbackValue(FakeNoParams());
    registerFallbackValue(FakeDeleteParams());
  });

  setUp(() {
    mockScan = MockScanCleanableItems();
    mockDelete = MockDeleteSelectedItems();
  });

  SmartCleanBloc buildBloc() => SmartCleanBloc(
        scanCleanableItems: mockScan,
        deleteSelectedItems: mockDelete,
      );

  // ---- Test data ----

  const tSubItem1 = CleanableSubItem(
    name: 'sub1',
    path: '/cache/sub1',
    sizeInBytes: 100,
  );
  const tSubItem2 = CleanableSubItem(
    name: 'sub2',
    path: '/cache/sub2',
    sizeInBytes: 200,
  );

  const tItemSafe = CleanableItem(
    name: 'Caches',
    description: 'App caches',
    path: '/Library/Caches',
    sizeInBytes: 1000,
    riskLevel: 'safe',
    subItems: [tSubItem1, tSubItem2],
  );

  const tItemModerate = CleanableItem(
    name: 'Logs',
    description: 'System logs',
    path: '/Library/Logs',
    sizeInBytes: 500,
    riskLevel: 'moderate',
  );

  const tItemNoSubs = CleanableItem(
    name: 'Trash',
    description: 'Trash',
    path: '/Trash',
    sizeInBytes: 2000,
    riskLevel: 'safe',
  );

  final tItems = [tItemSafe, tItemModerate];

  // ---- Tests ----

  group('initial state', () {
    test('should be SmartCleanInitial', () {
      final bloc = buildBloc();
      expect(bloc.state, isA<SmartCleanInitial>());
      bloc.close();
    });
  });

  group('ScanItems', () {
    blocTest<SmartCleanBloc, SmartCleanState>(
      'emits [Scanning, Loaded] when scan succeeds',
      build: () {
        when(() => mockScan(any())).thenAnswer((_) async => Right(tItems));
        return buildBloc();
      },
      act: (bloc) => bloc.add(ScanItems()),
      expect: () => [
        isA<SmartCleanScanning>(),
        isA<SmartCleanLoaded>()
            .having((s) => s.items.length, 'items.length', 2)
            .having((s) => s.totalCleanableSize, 'totalCleanableSize', 1500)
            .having((s) => s.selectedSize, 'selectedSize', 0),
      ],
      verify: (_) {
        verify(() => mockScan(any())).called(1);
      },
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'emits [Scanning, Error] when scan fails',
      build: () {
        when(() => mockScan(any()))
            .thenAnswer((_) async => const Left(ScanFailure('Scan failed')));
        return buildBloc();
      },
      act: (bloc) => bloc.add(ScanItems()),
      expect: () => [
        isA<SmartCleanScanning>(),
        isA<SmartCleanError>().having((s) => s.message, 'message', 'Scan failed'),
      ],
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'emits Loaded with empty list when no items found',
      build: () {
        when(() => mockScan(any()))
            .thenAnswer((_) async => const Right(<CleanableItem>[]));
        return buildBloc();
      },
      act: (bloc) => bloc.add(ScanItems()),
      expect: () => [
        isA<SmartCleanScanning>(),
        isA<SmartCleanLoaded>()
            .having((s) => s.items, 'items', isEmpty)
            .having((s) => s.totalCleanableSize, 'totalCleanableSize', 0)
            .having((s) => s.selectedSize, 'selectedSize', 0),
      ],
    );
  });

  group('ToggleItemSelection', () {
    blocTest<SmartCleanBloc, SmartCleanState>(
      'selects item and all its sub-items',
      build: () {
        when(() => mockScan(any())).thenAnswer((_) async => Right(tItems));
        return buildBloc();
      },
      seed: () => SmartCleanLoaded(
        items: tItems,
        totalCleanableSize: 1500,
        selectedSize: 0,
      ),
      act: (bloc) => bloc.add(const ToggleItemSelection(0)),
      expect: () => [
        isA<SmartCleanLoaded>()
            .having((s) => s.items[0].isSelected, 'item selected', true)
            .having(
              (s) => s.items[0].subItems.every((sub) => sub.isSelected),
              'all subs selected',
              true,
            )
            .having((s) => s.selectedSize, 'selectedSize', 300), // 100 + 200
      ],
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'deselects item and all its sub-items when already selected',
      build: () => buildBloc(),
      seed: () {
        final selectedItem = tItemSafe.copyWith(
          isSelected: true,
          subItems: tItemSafe.subItems
              .map((s) => s.copyWith(isSelected: true))
              .toList(),
        );
        return SmartCleanLoaded(
          items: [selectedItem, tItemModerate],
          totalCleanableSize: 1500,
          selectedSize: 300,
        );
      },
      act: (bloc) => bloc.add(const ToggleItemSelection(0)),
      expect: () => [
        isA<SmartCleanLoaded>()
            .having((s) => s.items[0].isSelected, 'item deselected', false)
            .having(
              (s) => s.items[0].subItems.every((sub) => !sub.isSelected),
              'all subs deselected',
              true,
            )
            .having((s) => s.selectedSize, 'selectedSize', 0),
      ],
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'does nothing when state is not SmartCleanLoaded',
      build: () => buildBloc(),
      act: (bloc) => bloc.add(const ToggleItemSelection(0)),
      expect: () => [],
    );
  });

  group('ToggleSubItemSelection', () {
    blocTest<SmartCleanBloc, SmartCleanState>(
      'selects a sub-item and marks parent as selected',
      build: () => buildBloc(),
      seed: () => SmartCleanLoaded(
        items: tItems,
        totalCleanableSize: 1500,
        selectedSize: 0,
      ),
      act: (bloc) => bloc.add(const ToggleSubItemSelection(0, 0)),
      expect: () => [
        isA<SmartCleanLoaded>()
            .having(
              (s) => s.items[0].subItems[0].isSelected,
              'sub selected',
              true,
            )
            .having(
              (s) => s.items[0].subItems[1].isSelected,
              'other sub unchanged',
              false,
            )
            .having((s) => s.items[0].isSelected, 'parent selected', true)
            .having((s) => s.selectedSize, 'selectedSize', 100),
      ],
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'deselects a sub-item and deselects parent when no subs selected',
      build: () => buildBloc(),
      seed: () {
        final selectedSub = tSubItem1.copyWith(isSelected: true);
        final item = tItemSafe.copyWith(
          isSelected: true,
          subItems: [selectedSub, tSubItem2],
        );
        return SmartCleanLoaded(
          items: [item, tItemModerate],
          totalCleanableSize: 1500,
          selectedSize: 100,
        );
      },
      act: (bloc) => bloc.add(const ToggleSubItemSelection(0, 0)),
      expect: () => [
        isA<SmartCleanLoaded>()
            .having(
              (s) => s.items[0].subItems[0].isSelected,
              'sub deselected',
              false,
            )
            .having(
              (s) => s.items[0].isSelected,
              'parent deselected',
              false,
            )
            .having((s) => s.selectedSize, 'selectedSize', 0),
      ],
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'keeps parent selected when other subs are still selected',
      build: () => buildBloc(),
      seed: () {
        final item = tItemSafe.copyWith(
          isSelected: true,
          subItems: [
            tSubItem1.copyWith(isSelected: true),
            tSubItem2.copyWith(isSelected: true),
          ],
        );
        return SmartCleanLoaded(
          items: [item, tItemModerate],
          totalCleanableSize: 1500,
          selectedSize: 300,
        );
      },
      act: (bloc) => bloc.add(const ToggleSubItemSelection(0, 0)),
      expect: () => [
        isA<SmartCleanLoaded>()
            .having(
              (s) => s.items[0].subItems[0].isSelected,
              'first sub deselected',
              false,
            )
            .having(
              (s) => s.items[0].subItems[1].isSelected,
              'second sub still selected',
              true,
            )
            .having(
              (s) => s.items[0].isSelected,
              'parent still selected',
              true,
            )
            .having((s) => s.selectedSize, 'selectedSize', 200),
      ],
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'does nothing when state is not SmartCleanLoaded',
      build: () => buildBloc(),
      act: (bloc) => bloc.add(const ToggleSubItemSelection(0, 0)),
      expect: () => [],
    );
  });

  group('SelectAllSafe', () {
    blocTest<SmartCleanBloc, SmartCleanState>(
      'selects only items with riskLevel safe',
      build: () => buildBloc(),
      seed: () => SmartCleanLoaded(
        items: tItems,
        totalCleanableSize: 1500,
        selectedSize: 0,
      ),
      act: (bloc) => bloc.add(SelectAllSafe()),
      expect: () => [
        isA<SmartCleanLoaded>()
            .having((s) => s.items[0].isSelected, 'safe item selected', true)
            .having(
              (s) => s.items[0].subItems.every((sub) => sub.isSelected),
              'safe subs selected',
              true,
            )
            .having(
              (s) => s.items[1].isSelected,
              'moderate item not selected',
              false,
            )
            .having((s) => s.selectedSize, 'selectedSize', 300),
      ],
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'selects safe item without sub-items (adds item size to selectedSize)',
      build: () => buildBloc(),
      seed: () => SmartCleanLoaded(
        items: [tItemNoSubs, tItemModerate],
        totalCleanableSize: 2500,
        selectedSize: 0,
      ),
      act: (bloc) => bloc.add(SelectAllSafe()),
      expect: () => [
        isA<SmartCleanLoaded>()
            .having((s) => s.items[0].isSelected, 'safe item selected', true)
            .having((s) => s.selectedSize, 'selectedSize', 2000),
      ],
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'does nothing when state is not SmartCleanLoaded',
      build: () => buildBloc(),
      act: (bloc) => bloc.add(SelectAllSafe()),
      expect: () => [],
    );
  });

  group('DeselectAll', () {
    blocTest<SmartCleanBloc, SmartCleanState>(
      'deselects all items and sub-items',
      build: () => buildBloc(),
      seed: () {
        final selectedItem = tItemSafe.copyWith(
          isSelected: true,
          subItems: tItemSafe.subItems
              .map((s) => s.copyWith(isSelected: true))
              .toList(),
        );
        final selectedModerate = tItemModerate.copyWith(isSelected: true);
        return SmartCleanLoaded(
          items: [selectedItem, selectedModerate],
          totalCleanableSize: 1500,
          selectedSize: 800,
        );
      },
      act: (bloc) => bloc.add(DeselectAll()),
      expect: () => [
        isA<SmartCleanLoaded>()
            .having(
              (s) => s.items.every((i) => !i.isSelected),
              'all items deselected',
              true,
            )
            .having(
              (s) => s.items[0].subItems.every((sub) => !sub.isSelected),
              'all subs deselected',
              true,
            )
            .having((s) => s.selectedSize, 'selectedSize', 0),
      ],
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'does nothing when state is not SmartCleanLoaded',
      build: () => buildBloc(),
      act: (bloc) => bloc.add(DeselectAll()),
      expect: () => [],
    );
  });

  group('DeleteSelected', () {
    blocTest<SmartCleanBloc, SmartCleanState>(
      'emits [Deleting, Deleted] when delete succeeds with sub-items selected',
      build: () {
        when(() => mockDelete(any()))
            .thenAnswer((_) async => const Right(true));
        return buildBloc();
      },
      seed: () {
        final item = tItemSafe.copyWith(
          isSelected: true,
          subItems: [
            tSubItem1.copyWith(isSelected: true),
            tSubItem2.copyWith(isSelected: true),
          ],
        );
        return SmartCleanLoaded(
          items: [item, tItemModerate],
          totalCleanableSize: 1500,
          selectedSize: 300,
        );
      },
      act: (bloc) => bloc.add(const DeleteSelected()),
      expect: () => [
        isA<SmartCleanDeleting>(),
        isA<SmartCleanDeleted>().having((s) => s.freedSpace, 'freedSpace', 300),
      ],
      verify: (_) {
        final captured = verify(() => mockDelete(captureAny())).captured;
        final params = captured.first as DeleteParams;
        expect(params.paths, ['/cache/sub1', '/cache/sub2']);
        expect(params.moveToTrash, true);
      },
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'emits [Deleting, Deleted] when deleting item without sub-items',
      build: () {
        when(() => mockDelete(any()))
            .thenAnswer((_) async => const Right(true));
        return buildBloc();
      },
      seed: () {
        final item = tItemModerate.copyWith(isSelected: true);
        return SmartCleanLoaded(
          items: [tItemSafe, item],
          totalCleanableSize: 1500,
          selectedSize: 500,
        );
      },
      act: (bloc) => bloc.add(const DeleteSelected()),
      expect: () => [
        isA<SmartCleanDeleting>(),
        isA<SmartCleanDeleted>().having((s) => s.freedSpace, 'freedSpace', 500),
      ],
      verify: (_) {
        final captured = verify(() => mockDelete(captureAny())).captured;
        final params = captured.first as DeleteParams;
        expect(params.paths, ['/Library/Logs']);
      },
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'passes moveToTrash false when specified',
      build: () {
        when(() => mockDelete(any()))
            .thenAnswer((_) async => const Right(true));
        return buildBloc();
      },
      seed: () {
        final item = tItemModerate.copyWith(isSelected: true);
        return SmartCleanLoaded(
          items: [item],
          totalCleanableSize: 500,
          selectedSize: 500,
        );
      },
      act: (bloc) => bloc.add(const DeleteSelected(moveToTrash: false)),
      expect: () => [
        isA<SmartCleanDeleting>(),
        isA<SmartCleanDeleted>(),
      ],
      verify: (_) {
        final captured = verify(() => mockDelete(captureAny())).captured;
        final params = captured.first as DeleteParams;
        expect(params.moveToTrash, false);
      },
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'emits [Deleting, Error] when delete fails',
      build: () {
        when(() => mockDelete(any()))
            .thenAnswer((_) async => const Left(DeleteFailure('Permission denied')));
        return buildBloc();
      },
      seed: () {
        final item = tItemModerate.copyWith(isSelected: true);
        return SmartCleanLoaded(
          items: [item],
          totalCleanableSize: 500,
          selectedSize: 500,
        );
      },
      act: (bloc) => bloc.add(const DeleteSelected()),
      expect: () => [
        isA<SmartCleanDeleting>(),
        isA<SmartCleanError>()
            .having((s) => s.message, 'message', 'Permission denied'),
      ],
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'does nothing when no items are selected',
      build: () => buildBloc(),
      seed: () => SmartCleanLoaded(
        items: tItems,
        totalCleanableSize: 1500,
        selectedSize: 0,
      ),
      act: (bloc) => bloc.add(const DeleteSelected()),
      expect: () => [],
    );

    blocTest<SmartCleanBloc, SmartCleanState>(
      'does nothing when state is not SmartCleanLoaded',
      build: () => buildBloc(),
      act: (bloc) => bloc.add(const DeleteSelected()),
      expect: () => [],
    );
  });
}
