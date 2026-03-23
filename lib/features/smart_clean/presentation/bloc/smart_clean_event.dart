import 'package:equatable/equatable.dart';

abstract class SmartCleanEvent extends Equatable {
  const SmartCleanEvent();

  @override
  List<Object?> get props => [];
}

class ScanItems extends SmartCleanEvent {}

class ToggleItemSelection extends SmartCleanEvent {
  final int index;
  const ToggleItemSelection(this.index);

  @override
  List<Object?> get props => [index];
}

class ToggleSubItemSelection extends SmartCleanEvent {
  final int itemIndex;
  final int subItemIndex;
  const ToggleSubItemSelection(this.itemIndex, this.subItemIndex);

  @override
  List<Object?> get props => [itemIndex, subItemIndex];
}

class SelectAllSafe extends SmartCleanEvent {}

class DeselectAll extends SmartCleanEvent {}

class DeleteSelected extends SmartCleanEvent {
  final bool moveToTrash;
  const DeleteSelected({this.moveToTrash = true});

  @override
  List<Object?> get props => [moveToTrash];
}
