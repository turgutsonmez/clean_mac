import 'package:clean_mac/core/error/failures.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DiskAccessFailure', () {
    test('should have default message', () {
      const failure = DiskAccessFailure();
      expect(failure.message, 'Disk erişim hatası');
    });

    test('should accept custom message', () {
      const failure = DiskAccessFailure('custom error');
      expect(failure.message, 'custom error');
    });

    test('props should contain message', () {
      const failure = DiskAccessFailure();
      expect(failure.props, ['Disk erişim hatası']);
    });

    test('two instances with same message should be equal', () {
      const a = DiskAccessFailure();
      const b = DiskAccessFailure();
      expect(a, equals(b));
    });

    test('two instances with different messages should not be equal', () {
      const a = DiskAccessFailure('error 1');
      const b = DiskAccessFailure('error 2');
      expect(a, isNot(equals(b)));
    });
  });

  group('PermissionFailure', () {
    test('should have default message', () {
      const failure = PermissionFailure();
      expect(failure.message, 'Yetki hatası: Tam disk erişimi gerekli');
    });

    test('should accept custom message', () {
      const failure = PermissionFailure('no permission');
      expect(failure.message, 'no permission');
    });

    test('props should contain message', () {
      const failure = PermissionFailure();
      expect(failure.props, ['Yetki hatası: Tam disk erişimi gerekli']);
    });

    test('two instances with same message should be equal', () {
      const a = PermissionFailure();
      const b = PermissionFailure();
      expect(a, equals(b));
    });

    test('two instances with different messages should not be equal', () {
      const a = PermissionFailure('msg1');
      const b = PermissionFailure('msg2');
      expect(a, isNot(equals(b)));
    });
  });

  group('ScanFailure', () {
    test('should have default message', () {
      const failure = ScanFailure();
      expect(failure.message, 'Tarama hatası');
    });

    test('should accept custom message', () {
      const failure = ScanFailure('scan failed');
      expect(failure.message, 'scan failed');
    });

    test('props should contain message', () {
      const failure = ScanFailure();
      expect(failure.props, ['Tarama hatası']);
    });

    test('two instances with same message should be equal', () {
      const a = ScanFailure();
      const b = ScanFailure();
      expect(a, equals(b));
    });

    test('two instances with different messages should not be equal', () {
      const a = ScanFailure('a');
      const b = ScanFailure('b');
      expect(a, isNot(equals(b)));
    });
  });

  group('DeleteFailure', () {
    test('should have default message', () {
      const failure = DeleteFailure();
      expect(failure.message, 'Silme hatası');
    });

    test('should accept custom message', () {
      const failure = DeleteFailure('delete failed');
      expect(failure.message, 'delete failed');
    });

    test('props should contain message', () {
      const failure = DeleteFailure();
      expect(failure.props, ['Silme hatası']);
    });

    test('two instances with same message should be equal', () {
      const a = DeleteFailure();
      const b = DeleteFailure();
      expect(a, equals(b));
    });

    test('two instances with different messages should not be equal', () {
      const a = DeleteFailure('x');
      const b = DeleteFailure('y');
      expect(a, isNot(equals(b)));
    });
  });

  group('PlatformFailure', () {
    test('should have default message', () {
      const failure = PlatformFailure();
      expect(failure.message, 'Platform hatası');
    });

    test('should accept custom message', () {
      const failure = PlatformFailure('platform error');
      expect(failure.message, 'platform error');
    });

    test('props should contain message', () {
      const failure = PlatformFailure();
      expect(failure.props, ['Platform hatası']);
    });

    test('two instances with same message should be equal', () {
      const a = PlatformFailure();
      const b = PlatformFailure();
      expect(a, equals(b));
    });

    test('two instances with different messages should not be equal', () {
      const a = PlatformFailure('p1');
      const b = PlatformFailure('p2');
      expect(a, isNot(equals(b)));
    });
  });

  group('Failure subclass cross-type equality', () {
    test('different failure types with same message should not be equal', () {
      const disk = DiskAccessFailure('error');
      const scan = ScanFailure('error');
      // Equatable considers type, so these should not be equal
      expect(disk, isNot(equals(scan)));
    });
  });
}
