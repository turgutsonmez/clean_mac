import 'package:equatable/equatable.dart';

class CategorySize extends Equatable {
  final String name;
  final String path;
  final int sizeInBytes;
  final bool isCleanable;

  const CategorySize({
    required this.name,
    required this.path,
    required this.sizeInBytes,
    this.isCleanable = false,
  });

  @override
  List<Object> get props => [name, path, sizeInBytes, isCleanable];
}
