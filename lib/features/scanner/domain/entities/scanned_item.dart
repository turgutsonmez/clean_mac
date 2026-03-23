import 'package:equatable/equatable.dart';

class ScannedItem extends Equatable {
  final String name;
  final String path;
  final int sizeInBytes;
  final bool isDirectory;

  const ScannedItem({
    required this.name,
    required this.path,
    required this.sizeInBytes,
    required this.isDirectory,
  });

  @override
  List<Object> get props => [name, path, sizeInBytes, isDirectory];
}
