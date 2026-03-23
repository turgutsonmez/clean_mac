import 'package:clean_mac/features/scanner/domain/entities/scanned_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScannedItem', () {
    const tItem = ScannedItem(
      name: 'Documents',
      path: '/Users/test/Documents',
      sizeInBytes: 1024,
      isDirectory: true,
    );

    test('should be a valid instance with correct properties', () {
      expect(tItem.name, 'Documents');
      expect(tItem.path, '/Users/test/Documents');
      expect(tItem.sizeInBytes, 1024);
      expect(tItem.isDirectory, true);
    });

    test('should support value equality for identical items', () {
      const tItemCopy = ScannedItem(
        name: 'Documents',
        path: '/Users/test/Documents',
        sizeInBytes: 1024,
        isDirectory: true,
      );
      expect(tItem, equals(tItemCopy));
    });

    test('should not be equal when name differs', () {
      const tDifferent = ScannedItem(
        name: 'Downloads',
        path: '/Users/test/Documents',
        sizeInBytes: 1024,
        isDirectory: true,
      );
      expect(tItem, isNot(equals(tDifferent)));
    });

    test('should not be equal when path differs', () {
      const tDifferent = ScannedItem(
        name: 'Documents',
        path: '/Users/test/Downloads',
        sizeInBytes: 1024,
        isDirectory: true,
      );
      expect(tItem, isNot(equals(tDifferent)));
    });

    test('should not be equal when sizeInBytes differs', () {
      const tDifferent = ScannedItem(
        name: 'Documents',
        path: '/Users/test/Documents',
        sizeInBytes: 2048,
        isDirectory: true,
      );
      expect(tItem, isNot(equals(tDifferent)));
    });

    test('should not be equal when isDirectory differs', () {
      const tDifferent = ScannedItem(
        name: 'Documents',
        path: '/Users/test/Documents',
        sizeInBytes: 1024,
        isDirectory: false,
      );
      expect(tItem, isNot(equals(tDifferent)));
    });

    test('props should contain all fields', () {
      expect(
        tItem.props,
        equals(['Documents', '/Users/test/Documents', 1024, true]),
      );
    });

    test('should support file items (isDirectory = false)', () {
      const tFile = ScannedItem(
        name: 'photo.jpg',
        path: '/Users/test/photo.jpg',
        sizeInBytes: 500000,
        isDirectory: false,
      );
      expect(tFile.isDirectory, false);
      expect(tFile.name, 'photo.jpg');
    });
  });
}
