import 'package:equatable/equatable.dart';
import 'package:clean_mac/features/dashboard/domain/entities/disk_info.dart';
import 'package:clean_mac/features/dashboard/domain/entities/category_size.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final DiskInfo diskInfo;
  final List<CategorySize> categorySizes;

  const DashboardLoaded({
    required this.diskInfo,
    required this.categorySizes,
  });

  @override
  List<Object?> get props => [diskInfo, categorySizes];
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
