import 'package:equatable/equatable.dart';

class DiskInfo extends Equatable {
  final int totalSpace;
  final int freeSpace;
  final int usedSpace;
  final String homeDirectory;

  const DiskInfo({
    required this.totalSpace,
    required this.freeSpace,
    required this.usedSpace,
    required this.homeDirectory,
  });

  double get usagePercentage =>
      totalSpace > 0 ? usedSpace / totalSpace : 0.0;

  @override
  List<Object> get props => [totalSpace, freeSpace, usedSpace, homeDirectory];
}
