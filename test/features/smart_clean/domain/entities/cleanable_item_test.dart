import 'package:flutter_test/flutter_test.dart';
import 'package:clean_mac/features/smart_clean/domain/entities/cleanable_item.dart';

void main() {
  group('CleanableSubItem', () {
    const subItem = CleanableSubItem(
      name: 'cache.db',
      path: '/tmp/cache.db',
      sizeInBytes: 1024,
    );

    test('should have correct default isSelected value', () {
      expect(subItem.isSelected, false);
    });

    test('props should contain all relevant fields', () {
      expect(subItem.props, [subItem.name, subItem.path, subItem.sizeInBytes, subItem.isSelected]);
    });

    test('two SubItems with same properties should be equal', () {
      const subItem2 = CleanableSubItem(
        name: 'cache.db',
        path: '/tmp/cache.db',
        sizeInBytes: 1024,
      );
      expect(subItem, equals(subItem2));
    });

    test('two SubItems with different properties should not be equal', () {
      const subItem2 = CleanableSubItem(
        name: 'other.db',
        path: '/tmp/other.db',
        sizeInBytes: 2048,
      );
      expect(subItem, isNot(equals(subItem2)));
    });

    test('copyWith isSelected should return new instance with updated value', () {
      final selected = subItem.copyWith(isSelected: true);
      expect(selected.isSelected, true);
      expect(selected.name, subItem.name);
      expect(selected.path, subItem.path);
      expect(selected.sizeInBytes, subItem.sizeInBytes);
    });

    test('copyWith with no arguments should return equivalent instance', () {
      final copy = subItem.copyWith();
      expect(copy, equals(subItem));
    });
  });

  group('CleanableItem', () {
    const subItem1 = CleanableSubItem(
      name: 'sub1',
      path: '/tmp/sub1',
      sizeInBytes: 512,
    );
    const subItem2 = CleanableSubItem(
      name: 'sub2',
      path: '/tmp/sub2',
      sizeInBytes: 256,
    );

    const item = CleanableItem(
      name: 'Caches',
      description: 'Application caches',
      path: '/Library/Caches',
      sizeInBytes: 4096,
      riskLevel: 'safe',
      subItems: [subItem1, subItem2],
    );

    test('should have correct default values', () {
      expect(item.isSelected, false);
    });

    test('props should contain all relevant fields except description', () {
      expect(item.props, [
        item.name,
        item.path,
        item.sizeInBytes,
        item.riskLevel,
        item.isSelected,
        item.subItems,
      ]);
    });

    test('two Items with same properties should be equal', () {
      const item2 = CleanableItem(
        name: 'Caches',
        description: 'Application caches',
        path: '/Library/Caches',
        sizeInBytes: 4096,
        riskLevel: 'safe',
        subItems: [subItem1, subItem2],
      );
      expect(item, equals(item2));
    });

    test('two Items with different names should not be equal', () {
      const item2 = CleanableItem(
        name: 'Logs',
        description: 'Application caches',
        path: '/Library/Caches',
        sizeInBytes: 4096,
        riskLevel: 'safe',
      );
      expect(item, isNot(equals(item2)));
    });

    test('items with different descriptions but same props should be equal', () {
      // description is NOT in props
      const item2 = CleanableItem(
        name: 'Caches',
        description: 'Different description',
        path: '/Library/Caches',
        sizeInBytes: 4096,
        riskLevel: 'safe',
        subItems: [subItem1, subItem2],
      );
      expect(item, equals(item2));
    });

    test('copyWith isSelected should return new instance', () {
      final selected = item.copyWith(isSelected: true);
      expect(selected.isSelected, true);
      expect(selected.name, item.name);
      expect(selected.path, item.path);
      expect(selected.sizeInBytes, item.sizeInBytes);
      expect(selected.riskLevel, item.riskLevel);
      expect(selected.subItems, item.subItems);
    });

    test('copyWith subItems should return new instance with updated subItems', () {
      const newSub = CleanableSubItem(
        name: 'new',
        path: '/tmp/new',
        sizeInBytes: 100,
      );
      final updated = item.copyWith(subItems: [newSub]);
      expect(updated.subItems, [newSub]);
      expect(updated.name, item.name);
    });

    test('copyWith sizeInBytes should return new instance with updated size', () {
      final updated = item.copyWith(sizeInBytes: 9999);
      expect(updated.sizeInBytes, 9999);
      expect(updated.name, item.name);
    });

    test('copyWith with no arguments should return equivalent instance', () {
      final copy = item.copyWith();
      expect(copy, equals(item));
    });

    test('default subItems should be empty list', () {
      const noSubs = CleanableItem(
        name: 'Test',
        description: 'desc',
        path: '/test',
        sizeInBytes: 0,
        riskLevel: 'safe',
      );
      expect(noSubs.subItems, isEmpty);
    });
  });
}
