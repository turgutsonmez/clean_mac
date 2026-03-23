import 'package:clean_mac/core/utils/file_size_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FileSizeFormatter.format', () {
    test('should return "0 B" for 0 bytes', () {
      expect(FileSizeFormatter.format(0), '0 B');
    });

    test('should return "0 B" for negative bytes', () {
      expect(FileSizeFormatter.format(-1), '0 B');
      expect(FileSizeFormatter.format(-1024), '0 B');
    });

    test('should format bytes correctly', () {
      expect(FileSizeFormatter.format(1), '1 B');
      expect(FileSizeFormatter.format(512), '512 B');
      expect(FileSizeFormatter.format(1023), '1023 B');
    });

    test('should format KB correctly', () {
      expect(FileSizeFormatter.format(1024), '1.0 KB');
      expect(FileSizeFormatter.format(1536), '1.5 KB');
      expect(FileSizeFormatter.format(10240), '10.0 KB');
    });

    test('should format MB correctly', () {
      expect(FileSizeFormatter.format(1024 * 1024), '1.0 MB');
      expect(FileSizeFormatter.format((1.5 * 1024 * 1024).toInt()), '1.5 MB');
    });

    test('should format GB correctly', () {
      expect(FileSizeFormatter.format(1024 * 1024 * 1024), '1.0 GB');
      expect(
        FileSizeFormatter.format((2.5 * 1024 * 1024 * 1024).toInt()),
        '2.5 GB',
      );
    });

    test('should format TB correctly', () {
      expect(
        FileSizeFormatter.format(1024 * 1024 * 1024 * 1024),
        '1.0 TB',
      );
    });

    test('should cap at TB even for very large values', () {
      final result = FileSizeFormatter.format(5 * 1024 * 1024 * 1024 * 1024);
      expect(result, '5.0 TB');
    });

    test('should round to 1 decimal place for non-byte units', () {
      // 1.99 KB = 2037.76 bytes
      expect(FileSizeFormatter.format(2038), '2.0 KB');
    });
  });

  group('FileSizeFormatter.formatCompact', () {
    test('should format values under 1 MB as KB', () {
      expect(FileSizeFormatter.formatCompact(512), '1 KB');
      expect(FileSizeFormatter.formatCompact(1024), '1 KB');
      expect(FileSizeFormatter.formatCompact(512 * 1024), '512 KB');
    });

    test('should format values under 1 GB as MB', () {
      expect(FileSizeFormatter.formatCompact(1024 * 1024), '1.0 MB');
      expect(
        FileSizeFormatter.formatCompact((500 * 1024 * 1024)),
        '500.0 MB',
      );
    });

    test('should format values 1 GB and above as GB', () {
      expect(FileSizeFormatter.formatCompact(1024 * 1024 * 1024), '1.0 GB');
      expect(
        FileSizeFormatter.formatCompact((2.5 * 1024 * 1024 * 1024).toInt()),
        '2.5 GB',
      );
    });

    test('should format 0 as KB', () {
      expect(FileSizeFormatter.formatCompact(0), '0 KB');
    });
  });
}
