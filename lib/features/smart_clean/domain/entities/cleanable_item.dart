import 'package:equatable/equatable.dart';

class CleanableItem extends Equatable {
  final String name;
  final String description;
  final String path;
  final int sizeInBytes;
  final String riskLevel;
  final bool isSelected;
  final List<CleanableSubItem> subItems;

  const CleanableItem({
    required this.name,
    required this.description,
    required this.path,
    required this.sizeInBytes,
    required this.riskLevel,
    this.isSelected = false,
    this.subItems = const [],
  });

  CleanableItem copyWith({
    bool? isSelected,
    List<CleanableSubItem>? subItems,
    int? sizeInBytes,
  }) {
    return CleanableItem(
      name: name,
      description: description,
      path: path,
      sizeInBytes: sizeInBytes ?? this.sizeInBytes,
      riskLevel: riskLevel,
      isSelected: isSelected ?? this.isSelected,
      subItems: subItems ?? this.subItems,
    );
  }

  @override
  List<Object?> get props =>
      [name, path, sizeInBytes, riskLevel, isSelected, subItems];
}

class CleanableSubItem extends Equatable {
  final String name;
  final String path;
  final int sizeInBytes;
  final bool isSelected;

  const CleanableSubItem({
    required this.name,
    required this.path,
    required this.sizeInBytes,
    this.isSelected = false,
  });

  CleanableSubItem copyWith({bool? isSelected}) {
    return CleanableSubItem(
      name: name,
      path: path,
      sizeInBytes: sizeInBytes,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  @override
  List<Object?> get props => [name, path, sizeInBytes, isSelected];
}
