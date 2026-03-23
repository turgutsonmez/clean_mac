import 'package:equatable/equatable.dart';
import 'package:clean_mac/features/smart_clean/domain/entities/cleanable_item.dart';

abstract class SmartCleanState extends Equatable {
  const SmartCleanState();

  @override
  List<Object?> get props => [];
}

class SmartCleanInitial extends SmartCleanState {}

class SmartCleanScanning extends SmartCleanState {}

class SmartCleanLoaded extends SmartCleanState {
  final List<CleanableItem> items;
  final int totalCleanableSize;
  final int selectedSize;

  const SmartCleanLoaded({
    required this.items,
    required this.totalCleanableSize,
    required this.selectedSize,
  });

  @override
  List<Object?> get props => [items, totalCleanableSize, selectedSize];
}

class SmartCleanDeleting extends SmartCleanState {
  final String message;
  const SmartCleanDeleting({this.message = 'Siliniyor...'});

  @override
  List<Object?> get props => [message];
}

class SmartCleanDeleted extends SmartCleanState {
  final int freedSpace;
  const SmartCleanDeleted(this.freedSpace);

  @override
  List<Object?> get props => [freedSpace];
}

class SmartCleanError extends SmartCleanState {
  final String message;
  const SmartCleanError(this.message);

  @override
  List<Object?> get props => [message];
}
