import 'package:equatable/equatable.dart';

abstract class ScannerEvent extends Equatable {
  const ScannerEvent();

  @override
  List<Object?> get props => [];
}

class StartScan extends ScannerEvent {
  final String path;
  const StartScan(this.path);

  @override
  List<Object?> get props => [path];
}

class NavigateToDirectory extends ScannerEvent {
  final String path;
  const NavigateToDirectory(this.path);

  @override
  List<Object?> get props => [path];
}

class NavigateBack extends ScannerEvent {}

class DeleteScannerItems extends ScannerEvent {
  final List<String> paths;
  final bool moveToTrash;
  const DeleteScannerItems(this.paths, {this.moveToTrash = true});

  @override
  List<Object?> get props => [paths, moveToTrash];
}
