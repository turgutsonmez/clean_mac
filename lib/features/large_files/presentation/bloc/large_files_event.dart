import 'package:equatable/equatable.dart';

abstract class LargeFilesEvent extends Equatable {
  const LargeFilesEvent();

  @override
  List<Object?> get props => [];
}

class SearchLargeFiles extends LargeFilesEvent {
  final int minSizeMB;
  const SearchLargeFiles({this.minSizeMB = 100});

  @override
  List<Object?> get props => [minSizeMB];
}

class ToggleFileSelection extends LargeFilesEvent {
  final int index;
  const ToggleFileSelection(this.index);

  @override
  List<Object?> get props => [index];
}

class SelectAllFiles extends LargeFilesEvent {}

class DeselectAllFiles extends LargeFilesEvent {}

class DeleteSelectedFiles extends LargeFilesEvent {
  final bool moveToTrash;
  const DeleteSelectedFiles({this.moveToTrash = true});

  @override
  List<Object?> get props => [moveToTrash];
}
