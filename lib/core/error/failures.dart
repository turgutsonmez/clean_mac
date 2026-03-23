import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class DiskAccessFailure extends Failure {
  const DiskAccessFailure([String message = 'Disk erişim hatası']) : super(message);
}

class PermissionFailure extends Failure {
  const PermissionFailure([String message = 'Yetki hatası: Tam disk erişimi gerekli']) : super(message);
}

class ScanFailure extends Failure {
  const ScanFailure([String message = 'Tarama hatası']) : super(message);
}

class DeleteFailure extends Failure {
  const DeleteFailure([String message = 'Silme hatası']) : super(message);
}

class PlatformFailure extends Failure {
  const PlatformFailure([String message = 'Platform hatası']) : super(message);
}
