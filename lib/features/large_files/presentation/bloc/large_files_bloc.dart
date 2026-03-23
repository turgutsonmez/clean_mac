import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clean_mac/features/large_files/domain/entities/large_file.dart';
import 'package:clean_mac/features/large_files/domain/usecases/find_large_files.dart';
import 'package:clean_mac/features/large_files/domain/repositories/large_files_repository.dart';
import 'large_files_event.dart';
import 'large_files_state.dart';

class LargeFilesBloc extends Bloc<LargeFilesEvent, LargeFilesState> {
  final FindLargeFiles findLargeFiles;
  final LargeFilesRepository repository;

  LargeFilesBloc({
    required this.findLargeFiles,
    required this.repository,
  }) : super(LargeFilesInitial()) {
    on<SearchLargeFiles>(_onSearch);
    on<ToggleFileSelection>(_onToggle);
    on<SelectAllFiles>(_onSelectAll);
    on<DeselectAllFiles>(_onDeselectAll);
    on<DeleteSelectedFiles>(_onDelete);
  }

  Future<void> _onSearch(SearchLargeFiles event, Emitter<LargeFilesState> emit) async {
    emit(LargeFilesSearching());
    final result = await findLargeFiles(
      LargeFilesParams(minSizeBytes: event.minSizeMB * 1024 * 1024),
    );
    result.fold(
      (failure) => emit(LargeFilesError(failure.message)),
      (files) => emit(_buildLoaded(files)),
    );
  }

  void _onToggle(ToggleFileSelection event, Emitter<LargeFilesState> emit) {
    if (state is! LargeFilesLoaded) return;
    final current = state as LargeFilesLoaded;
    final files = List<LargeFile>.from(current.files);
    files[event.index] = files[event.index].copyWith(
      isSelected: !files[event.index].isSelected,
    );
    emit(_buildLoaded(files));
  }

  void _onSelectAll(SelectAllFiles event, Emitter<LargeFilesState> emit) {
    if (state is! LargeFilesLoaded) return;
    final current = state as LargeFilesLoaded;
    final files = current.files.map((f) => f.copyWith(isSelected: true)).toList();
    emit(_buildLoaded(files));
  }

  void _onDeselectAll(DeselectAllFiles event, Emitter<LargeFilesState> emit) {
    if (state is! LargeFilesLoaded) return;
    final current = state as LargeFilesLoaded;
    final files = current.files.map((f) => f.copyWith(isSelected: false)).toList();
    emit(_buildLoaded(files));
  }

  Future<void> _onDelete(DeleteSelectedFiles event, Emitter<LargeFilesState> emit) async {
    if (state is! LargeFilesLoaded) return;
    final current = state as LargeFilesLoaded;
    final selected = current.files.where((f) => f.isSelected).toList();
    if (selected.isEmpty) return;

    final paths = selected.map((f) => f.path).toList();
    final freedSpace = selected.fold<int>(0, (sum, f) => sum + f.sizeInBytes);

    emit(LargeFilesDeleting());
    final result = await repository.deleteFiles(paths, moveToTrash: event.moveToTrash);
    result.fold(
      (failure) => emit(LargeFilesError(failure.message)),
      (_) => emit(LargeFilesDeleted(freedSpace)),
    );
  }

  LargeFilesLoaded _buildLoaded(List<LargeFile> files) {
    final selected = files.where((f) => f.isSelected);
    return LargeFilesLoaded(
      files: files,
      selectedCount: selected.length,
      selectedSize: selected.fold<int>(0, (sum, f) => sum + f.sizeInBytes),
    );
  }
}
