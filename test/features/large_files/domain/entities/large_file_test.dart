import 'package:clean_mac/features/large_files/domain/entities/large_file.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const tFile = LargeFile(
    name: 'movie.mkv',
    path: '/Users/test/Downloads/movie.mkv',
    sizeInBytes: 524288000,
    modifiedDate: '2025-12-01',
    extension: '.mkv',
  );

  group('LargeFile', () {
    test('should have isSelected default to false', () {
      expect(tFile.isSelected, false);
    });

    test('should support value equality for identical objects', () {
      const tFile2 = LargeFile(
        name: 'movie.mkv',
        path: '/Users/test/Downloads/movie.mkv',
        sizeInBytes: 524288000,
        modifiedDate: '2025-12-01',
        extension: '.mkv',
      );
      expect(tFile, equals(tFile2));
    });

    test('should not be equal when any property differs', () {
      const tFileDifferentName = LargeFile(
        name: 'other.mkv',
        path: '/Users/test/Downloads/movie.mkv',
        sizeInBytes: 524288000,
        modifiedDate: '2025-12-01',
        extension: '.mkv',
      );
      expect(tFile, isNot(equals(tFileDifferentName)));
    });

    test('should not be equal when isSelected differs', () {
      const tFileSelected = LargeFile(
        name: 'movie.mkv',
        path: '/Users/test/Downloads/movie.mkv',
        sizeInBytes: 524288000,
        modifiedDate: '2025-12-01',
        extension: '.mkv',
        isSelected: true,
      );
      expect(tFile, isNot(equals(tFileSelected)));
    });

    group('copyWith', () {
      test('should return a new LargeFile with isSelected toggled to true', () {
        final result = tFile.copyWith(isSelected: true);
        expect(result.isSelected, true);
        expect(result.name, tFile.name);
        expect(result.path, tFile.path);
        expect(result.sizeInBytes, tFile.sizeInBytes);
        expect(result.modifiedDate, tFile.modifiedDate);
        expect(result.extension, tFile.extension);
      });

      test('should keep isSelected unchanged when not provided', () {
        final result = tFile.copyWith();
        expect(result.isSelected, tFile.isSelected);
      });

      test('should return a new instance, not mutate the original', () {
        final result = tFile.copyWith(isSelected: true);
        expect(tFile.isSelected, false);
        expect(result.isSelected, true);
      });
    });

    group('props', () {
      test('should contain all properties', () {
        expect(tFile.props, [
          'movie.mkv',
          '/Users/test/Downloads/movie.mkv',
          524288000,
          '2025-12-01',
          '.mkv',
          false,
        ]);
      });
    });
  });
}
