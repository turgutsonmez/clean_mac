import 'package:flutter/material.dart';
import 'package:clean_mac/core/utils/file_size_formatter.dart';

class SizeIndicator extends StatelessWidget {
  final int sizeInBytes;
  final double? maxWidth;

  const SizeIndicator({
    super.key,
    required this.sizeInBytes,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _getColor().withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        FileSizeFormatter.format(sizeInBytes),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: _getColor(),
        ),
      ),
    );
  }

  Color _getColor() {
    final gb = sizeInBytes / (1024 * 1024 * 1024);
    if (gb >= 10) return const Color(0xFFFF3B30);
    if (gb >= 1) return const Color(0xFFFF9500);
    return const Color(0xFF8E8E93);
  }
}
