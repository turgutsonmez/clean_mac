class DiskAccessException implements Exception {
  final String message;
  const DiskAccessException([this.message = 'Disk access error']);
}

class PermissionException implements Exception {
  final String message;
  const PermissionException([this.message = 'Permission denied']);
}

class ScanException implements Exception {
  final String message;
  const ScanException([this.message = 'Scan error']);
}

class DeleteException implements Exception {
  final String message;
  const DeleteException([this.message = 'Delete error']);
}
