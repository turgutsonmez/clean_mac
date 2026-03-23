import 'package:equatable/equatable.dart';
import 'package:clean_mac/features/scanner/domain/entities/scanned_item.dart';

abstract class ScannerState extends Equatable {
  const ScannerState();

  @override
  List<Object?> get props => [];
}

class ScannerInitial extends ScannerState {}

class ScannerLoading extends ScannerState {}

class ScannerLoaded extends ScannerState {
  final List<ScannedItem> items;
  final String currentPath;
  final List<String> pathHistory;

  const ScannerLoaded({
    required this.items,
    required this.currentPath,
    required this.pathHistory,
  });

  bool get canGoBack => pathHistory.isNotEmpty;

  @override
  List<Object?> get props => [items, currentPath, pathHistory];
}

class ScannerError extends ScannerState {
  final String message;
  const ScannerError(this.message);

  @override
  List<Object?> get props => [message];
}
