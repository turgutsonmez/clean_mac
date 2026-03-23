import 'package:equatable/equatable.dart';
import 'package:clean_mac/features/large_files/domain/entities/large_file.dart';

abstract class LargeFilesState extends Equatable {
  const LargeFilesState();

  @override
  List<Object?> get props => [];
}

class LargeFilesInitial extends LargeFilesState {}

class LargeFilesSearching extends LargeFilesState {}

class LargeFilesLoaded extends LargeFilesState {
  final List<LargeFile> files;
  final int selectedCount;
  final int selectedSize;

  const LargeFilesLoaded({
    required this.files,
    required this.selectedCount,
    required this.selectedSize,
  });

  @override
  List<Object?> get props => [files, selectedCount, selectedSize];
}

class LargeFilesDeleting extends LargeFilesState {}

class LargeFilesDeleted extends LargeFilesState {
  final int freedSpace;
  const LargeFilesDeleted(this.freedSpace);

  @override
  List<Object?> get props => [freedSpace];
}

class LargeFilesError extends LargeFilesState {
  final String message;
  const LargeFilesError(this.message);

  @override
  List<Object?> get props => [message];
}
