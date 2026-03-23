import 'package:clean_mac/features/dashboard/domain/entities/disk_info.dart';
import 'package:clean_mac/features/dashboard/domain/entities/category_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DiskInfo', () {
    const diskInfo = DiskInfo(
      totalSpace: 500000000000,
      freeSpace: 200000000000,
      usedSpace: 300000000000,
      homeDirectory: '/Users/test',
    );

    test('should be a valid entity with correct properties', () {
      expect(diskInfo.totalSpace, 500000000000);
      expect(diskInfo.freeSpace, 200000000000);
      expect(diskInfo.usedSpace, 300000000000);
      expect(diskInfo.homeDirectory, '/Users/test');
    });

    group('usagePercentage', () {
      test('should return correct usage percentage', () {
        expect(diskInfo.usagePercentage, 0.6);
      });

      test('should return 0.0 when totalSpace is 0', () {
        const zeroDisk = DiskInfo(
          totalSpace: 0,
          freeSpace: 0,
          usedSpace: 0,
          homeDirectory: '/Users/test',
        );
        expect(zeroDisk.usagePercentage, 0.0);
      });

      test('should return 1.0 when disk is fully used', () {
        const fullDisk = DiskInfo(
          totalSpace: 100,
          freeSpace: 0,
          usedSpace: 100,
          homeDirectory: '/Users/test',
        );
        expect(fullDisk.usagePercentage, 1.0);
      });

      test('should return 0.0 when disk is completely free', () {
        const emptyDisk = DiskInfo(
          totalSpace: 100,
          freeSpace: 100,
          usedSpace: 0,
          homeDirectory: '/Users/test',
        );
        expect(emptyDisk.usagePercentage, 0.0);
      });
    });

    group('equality', () {
      test('should be equal when all properties are the same', () {
        const diskInfo2 = DiskInfo(
          totalSpace: 500000000000,
          freeSpace: 200000000000,
          usedSpace: 300000000000,
          homeDirectory: '/Users/test',
        );
        expect(diskInfo, equals(diskInfo2));
      });

      test('should not be equal when totalSpace differs', () {
        const diskInfo2 = DiskInfo(
          totalSpace: 999,
          freeSpace: 200000000000,
          usedSpace: 300000000000,
          homeDirectory: '/Users/test',
        );
        expect(diskInfo, isNot(equals(diskInfo2)));
      });

      test('should not be equal when freeSpace differs', () {
        const diskInfo2 = DiskInfo(
          totalSpace: 500000000000,
          freeSpace: 999,
          usedSpace: 300000000000,
          homeDirectory: '/Users/test',
        );
        expect(diskInfo, isNot(equals(diskInfo2)));
      });

      test('should not be equal when usedSpace differs', () {
        const diskInfo2 = DiskInfo(
          totalSpace: 500000000000,
          freeSpace: 200000000000,
          usedSpace: 999,
          homeDirectory: '/Users/test',
        );
        expect(diskInfo, isNot(equals(diskInfo2)));
      });

      test('should not be equal when homeDirectory differs', () {
        const diskInfo2 = DiskInfo(
          totalSpace: 500000000000,
          freeSpace: 200000000000,
          usedSpace: 300000000000,
          homeDirectory: '/Users/other',
        );
        expect(diskInfo, isNot(equals(diskInfo2)));
      });
    });

    test('props should contain all fields', () {
      expect(
        diskInfo.props,
        [500000000000, 200000000000, 300000000000, '/Users/test'],
      );
    });
  });

  group('CategorySize', () {
    const categorySize = CategorySize(
      name: 'Downloads',
      path: '~/Downloads',
      sizeInBytes: 1024000,
      isCleanable: true,
    );

    test('should be a valid entity with correct properties', () {
      expect(categorySize.name, 'Downloads');
      expect(categorySize.path, '~/Downloads');
      expect(categorySize.sizeInBytes, 1024000);
      expect(categorySize.isCleanable, true);
    });

    test('isCleanable should default to false', () {
      const category = CategorySize(
        name: 'Documents',
        path: '~/Documents',
        sizeInBytes: 2048,
      );
      expect(category.isCleanable, false);
    });

    group('equality', () {
      test('should be equal when all properties are the same', () {
        const categorySize2 = CategorySize(
          name: 'Downloads',
          path: '~/Downloads',
          sizeInBytes: 1024000,
          isCleanable: true,
        );
        expect(categorySize, equals(categorySize2));
      });

      test('should not be equal when name differs', () {
        const categorySize2 = CategorySize(
          name: 'Other',
          path: '~/Downloads',
          sizeInBytes: 1024000,
          isCleanable: true,
        );
        expect(categorySize, isNot(equals(categorySize2)));
      });

      test('should not be equal when path differs', () {
        const categorySize2 = CategorySize(
          name: 'Downloads',
          path: '~/Other',
          sizeInBytes: 1024000,
          isCleanable: true,
        );
        expect(categorySize, isNot(equals(categorySize2)));
      });

      test('should not be equal when sizeInBytes differs', () {
        const categorySize2 = CategorySize(
          name: 'Downloads',
          path: '~/Downloads',
          sizeInBytes: 999,
          isCleanable: true,
        );
        expect(categorySize, isNot(equals(categorySize2)));
      });

      test('should not be equal when isCleanable differs', () {
        const categorySize2 = CategorySize(
          name: 'Downloads',
          path: '~/Downloads',
          sizeInBytes: 1024000,
          isCleanable: false,
        );
        expect(categorySize, isNot(equals(categorySize2)));
      });
    });

    test('props should contain all fields', () {
      expect(
        categorySize.props,
        ['Downloads', '~/Downloads', 1024000, true],
      );
    });
  });
}
