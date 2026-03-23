import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clean_mac/features/scanner/domain/usecases/scan_directory.dart';
import 'scanner_event.dart';
import 'scanner_state.dart';

class ScannerBloc extends Bloc<ScannerEvent, ScannerState> {
  final ScanDirectory scanDirectory;

  ScannerBloc({required this.scanDirectory}) : super(ScannerInitial()) {
    on<StartScan>(_onStartScan);
    on<NavigateToDirectory>(_onNavigateToDirectory);
    on<NavigateBack>(_onNavigateBack);
  }

  Future<void> _onStartScan(StartScan event, Emitter<ScannerState> emit) async {
    emit(ScannerLoading());
    final result = await scanDirectory(ScanParams(event.path));
    result.fold(
      (failure) => emit(ScannerError(failure.message)),
      (items) => emit(ScannerLoaded(
        items: items,
        currentPath: event.path,
        pathHistory: const [],
      )),
    );
  }

  Future<void> _onNavigateToDirectory(
    NavigateToDirectory event,
    Emitter<ScannerState> emit,
  ) async {
    final currentState = state;
    emit(ScannerLoading());
    final result = await scanDirectory(ScanParams(event.path));
    result.fold(
      (failure) => emit(ScannerError(failure.message)),
      (items) {
        final history = <String>[];
        if (currentState is ScannerLoaded) {
          history.addAll(currentState.pathHistory);
          history.add(currentState.currentPath);
        }
        emit(ScannerLoaded(
          items: items,
          currentPath: event.path,
          pathHistory: history,
        ));
      },
    );
  }

  Future<void> _onNavigateBack(
    NavigateBack event,
    Emitter<ScannerState> emit,
  ) async {
    if (state is! ScannerLoaded) return;
    final current = state as ScannerLoaded;
    if (!current.canGoBack) return;

    final previousPath = current.pathHistory.last;
    final newHistory = List<String>.from(current.pathHistory)..removeLast();

    emit(ScannerLoading());
    final result = await scanDirectory(ScanParams(previousPath));
    result.fold(
      (failure) => emit(ScannerError(failure.message)),
      (items) => emit(ScannerLoaded(
        items: items,
        currentPath: previousPath,
        pathHistory: newHistory,
      )),
    );
  }
}
