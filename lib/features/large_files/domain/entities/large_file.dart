import 'package:equatable/equatable.dart';

class LargeFile extends Equatable {
  final String name;
  final String path;
  final int sizeInBytes;
  final String modifiedDate;
  final String extension;
  final bool isSelected;

  const LargeFile({
    required this.name,
    required this.path,
    required this.sizeInBytes,
    required this.modifiedDate,
    required this.extension,
    this.isSelected = false,
  });

  LargeFile copyWith({bool? isSelected}) {
    return LargeFile(
      name: name,
      path: path,
      sizeInBytes: sizeInBytes,
      modifiedDate: modifiedDate,
      extension: extension,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  @override
  List<Object?> get props => [name, path, sizeInBytes, modifiedDate, extension, isSelected];
}
