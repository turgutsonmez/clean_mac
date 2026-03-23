import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clean_mac/core/usecase/usecase.dart';
import 'package:clean_mac/features/smart_clean/domain/entities/cleanable_item.dart';
import 'package:clean_mac/features/smart_clean/domain/usecases/scan_cleanable_items.dart';
import 'package:clean_mac/features/smart_clean/domain/usecases/delete_selected_items.dart';
import 'smart_clean_event.dart';
import 'smart_clean_state.dart';

class SmartCleanBloc extends Bloc<SmartCleanEvent, SmartCleanState> {
  final ScanCleanableItems scanCleanableItems;
  final DeleteSelectedItems deleteSelectedItems;

  SmartCleanBloc({
    required this.scanCleanableItems,
    required this.deleteSelectedItems,
  }) : super(SmartCleanInitial()) {
    on<ScanItems>(_onScanItems);
    on<ToggleItemSelection>(_onToggleItem);
    on<ToggleSubItemSelection>(_onToggleSubItem);
    on<SelectAllSafe>(_onSelectAllSafe);
    on<DeselectAll>(_onDeselectAll);
    on<DeleteSelected>(_onDeleteSelected);
  }

  Future<void> _onScanItems(ScanItems event, Emitter<SmartCleanState> emit) async {
    emit(SmartCleanScanning());
    final result = await scanCleanableItems(NoParams());
    result.fold(
      (failure) => emit(SmartCleanError(failure.message)),
      (items) => emit(_buildLoadedState(items)),
    );
  }

  void _onToggleItem(ToggleItemSelection event, Emitter<SmartCleanState> emit) {
    if (state is! SmartCleanLoaded) return;
    final current = state as SmartCleanLoaded;
    final items = List<CleanableItem>.from(current.items);
    final item = items[event.index];
    final newSelected = !item.isSelected;

    items[event.index] = item.copyWith(
      isSelected: newSelected,
      subItems: item.subItems
          .map((s) => s.copyWith(isSelected: newSelected))
          .toList(),
    );
    emit(_buildLoadedState(items));
  }

  void _onToggleSubItem(ToggleSubItemSelection event, Emitter<SmartCleanState> emit) {
    if (state is! SmartCleanLoaded) return;
    final current = state as SmartCleanLoaded;
    final items = List<CleanableItem>.from(current.items);
    final item = items[event.itemIndex];
    final subItems = List<CleanableSubItem>.from(item.subItems);
    subItems[event.subItemIndex] = subItems[event.subItemIndex]
        .copyWith(isSelected: !subItems[event.subItemIndex].isSelected);

    final anySelected = subItems.any((s) => s.isSelected);
    items[event.itemIndex] = item.copyWith(
      isSelected: anySelected,
      subItems: subItems,
    );
    emit(_buildLoadedState(items));
  }

  void _onSelectAllSafe(SelectAllSafe event, Emitter<SmartCleanState> emit) {
    if (state is! SmartCleanLoaded) return;
    final current = state as SmartCleanLoaded;
    final items = current.items.map((item) {
      if (item.riskLevel == 'safe') {
        return item.copyWith(
          isSelected: true,
          subItems: item.subItems.map((s) => s.copyWith(isSelected: true)).toList(),
        );
      }
      return item;
    }).toList();
    emit(_buildLoadedState(items));
  }

  void _onDeselectAll(DeselectAll event, Emitter<SmartCleanState> emit) {
    if (state is! SmartCleanLoaded) return;
    final current = state as SmartCleanLoaded;
    final items = current.items.map((item) => item.copyWith(
      isSelected: false,
      subItems: item.subItems.map((s) => s.copyWith(isSelected: false)).toList(),
    )).toList();
    emit(_buildLoadedState(items));
  }

  Future<void> _onDeleteSelected(DeleteSelected event, Emitter<SmartCleanState> emit) async {
    if (state is! SmartCleanLoaded) return;
    final current = state as SmartCleanLoaded;

    final pathsToDelete = <String>[];
    int freedSpace = 0;

    for (final item in current.items) {
      if (item.isSelected && item.subItems.isEmpty) {
        pathsToDelete.add(item.path);
        freedSpace += item.sizeInBytes;
      } else {
        for (final sub in item.subItems) {
          if (sub.isSelected) {
            pathsToDelete.add(sub.path);
            freedSpace += sub.sizeInBytes;
          }
        }
      }
    }

    if (pathsToDelete.isEmpty) return;

    emit(SmartCleanDeleting(
      message: '${pathsToDelete.length} öğe siliniyor...',
    ));

    final result = await deleteSelectedItems(
      DeleteParams(paths: pathsToDelete, moveToTrash: event.moveToTrash),
    );

    result.fold(
      (failure) => emit(SmartCleanError(failure.message)),
      (_) => emit(SmartCleanDeleted(freedSpace)),
    );
  }

  SmartCleanLoaded _buildLoadedState(List<CleanableItem> items) {
    final totalSize = items.fold<int>(0, (sum, i) => sum + i.sizeInBytes);
    int selectedSize = 0;
    for (final item in items) {
      if (item.isSelected && item.subItems.isEmpty) {
        selectedSize += item.sizeInBytes;
      } else {
        for (final sub in item.subItems) {
          if (sub.isSelected) selectedSize += sub.sizeInBytes;
        }
      }
    }
    return SmartCleanLoaded(
      items: items,
      totalCleanableSize: totalSize,
      selectedSize: selectedSize,
    );
  }
}
