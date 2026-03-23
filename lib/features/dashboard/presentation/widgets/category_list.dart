import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:clean_mac/core/l10n/app_localizations.dart';
import 'package:clean_mac/core/theme/app_theme.dart';
import 'package:clean_mac/core/utils/file_size_formatter.dart';
import 'package:clean_mac/features/dashboard/domain/entities/category_size.dart';

class CategoryList extends StatelessWidget {
  final List<CategorySize> categories;

  const CategoryList({super.key, required this.categories});

  static const _green = Color(0xFF30D158);

  @override
  Widget build(BuildContext context) {
    final isDark =
        MacosTheme.of(context).brightness == Brightness.dark;
    final totalSize =
        categories.fold<int>(0, (sum, c) => sum + c.sizeInBytes);
    final labelColor = isDark ? Colors.white : const Color(0xFF1D1D1F);
    final secondaryLabel =
        isDark ? const Color(0xFF98989D) : const Color(0xFF86868B);
    final dividerColor =
        isDark ? const Color(0xFF3A3A3C) : const Color(0xFFF0F0F2);
    final hoverBg =
        isDark ? const Color(0xFF3A3A3C) : const Color(0xFFF9F9FB);

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2C2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF5856D6), Color(0xFFAF52DE)],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                tr('category_distribution'),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: labelColor,
                  letterSpacing: -0.3,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF3A3A3C)
                      : const Color(0xFFF2F2F7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${tr('total_colon')} ${FileSizeFormatter.format(totalSize)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: secondaryLabel,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Segmented bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 20,
              child: Row(
                children: List.generate(categories.length, (i) {
                  final ratio = totalSize > 0
                      ? categories[i].sizeInBytes / totalSize
                      : 0.0;
                  if (ratio < 0.01) return const SizedBox.shrink();
                  final color = AppTheme
                      .categoryColors[i % AppTheme.categoryColors.length];
                  return Expanded(
                    flex: (ratio * 1000).toInt(),
                    child: Tooltip(
                      message:
                          '${categories[i].name}: ${FileSizeFormatter.format(categories[i].sizeInBytes)}',
                      child: Container(
                        margin: EdgeInsets.only(
                          right: i < categories.length - 1 ? 2 : 0,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              color,
                              color.withValues(alpha: 0.8),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Category rows
          ...List.generate(categories.length, (i) {
            final cat = categories[i];
            final ratio =
                totalSize > 0 ? cat.sizeInBytes / totalSize : 0.0;
            final color = AppTheme
                .categoryColors[i % AppTheme.categoryColors.length];
            final barMaxWidth = 80.0;

            return Column(
              children: [
                if (i == 0)
                  Divider(height: 1, color: dividerColor),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      // Color dot
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Category name
                      Expanded(
                        flex: 3,
                        child: Text(
                          cat.name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: labelColor,
                            letterSpacing: -0.1,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      // Cleanable badge
                      if (cat.isCleanable)
                        Container(
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: _green.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tr('cleanable'),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: _green,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),

                      // Mini bar
                      SizedBox(
                        width: barMaxWidth,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: SizedBox(
                            height: 6,
                            child: Stack(
                              children: [
                                Container(
                                  color: isDark
                                      ? const Color(0xFF3A3A3C)
                                      : const Color(0xFFEEEEF0),
                                ),
                                FractionallySizedBox(
                                  widthFactor: math.min(ratio, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          color,
                                          color.withValues(alpha: 0.7),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Percentage
                      SizedBox(
                        width: 48,
                        child: Text(
                          '${(ratio * 100).toStringAsFixed(1)}%',
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: secondaryLabel,
                            fontFeatures: const [
                              FontFeature.tabularFigures()
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Size
                      SizedBox(
                        width: 80,
                        child: Text(
                          FileSizeFormatter.format(cat.sizeInBytes),
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: labelColor,
                            fontFeatures: const [
                              FontFeature.tabularFigures()
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < categories.length - 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Divider(height: 1, color: dividerColor),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
