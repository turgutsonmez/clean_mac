import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:clean_mac/core/l10n/app_localizations.dart';
import 'package:clean_mac/core/utils/file_size_formatter.dart';
import 'package:clean_mac/features/dashboard/domain/entities/disk_info.dart';

class DiskUsageChart extends StatelessWidget {
  final DiskInfo diskInfo;

  const DiskUsageChart({super.key, required this.diskInfo});

  static const _blue = Color(0xFF0A84FF);
  static const _green = Color(0xFF30D158);
  static const _orange = Color(0xFFFF9F0A);
  static const _red = Color(0xFFFF453A);

  Color _usageColor(double pct) {
    if (pct >= 0.9) return _red;
    if (pct >= 0.75) return _orange;
    return _blue;
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        MacosTheme.of(context).brightness == Brightness.dark;
    final pct = diskInfo.usagePercentage;
    final accent = _usageColor(pct);
    final freeColor = isDark
        ? const Color(0xFF3A3A3C)
        : const Color(0xFFE8E8ED);
    final labelColor = isDark ? Colors.white : const Color(0xFF1D1D1F);
    final secondaryLabel =
        isDark ? const Color(0xFF98989D) : const Color(0xFF86868B);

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
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [accent, accent.withValues(alpha: 0.5)],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                tr('disk_usage'),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: labelColor,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Chart + Info
          SizedBox(
            height: 200,
            child: Row(
              children: [
                // Donut chart
                SizedBox(
                  width: 200,
                  height: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 4,
                          centerSpaceRadius: 62,
                          startDegreeOffset: -90,
                          sections: [
                            PieChartSectionData(
                              value: diskInfo.usedSpace.toDouble(),
                              gradient: SweepGradient(
                                colors: [
                                  accent,
                                  accent.withValues(alpha: 0.7),
                                ],
                              ),
                              radius: 28,
                              showTitle: false,
                            ),
                            PieChartSectionData(
                              value: diskInfo.freeSpace.toDouble(),
                              color: freeColor,
                              radius: 24,
                              showTitle: false,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(pct * 100).toInt()}%',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: accent,
                              letterSpacing: -1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tr('in_use'),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: secondaryLabel,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 36),

                // Info panel
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _InfoTile(
                        label: tr('total'),
                        value: FileSizeFormatter.format(diskInfo.totalSpace),
                        dotColor: secondaryLabel,
                        valueColor: labelColor,
                        secondaryColor: secondaryLabel,
                      ),
                      const SizedBox(height: 14),
                      _InfoTile(
                        label: tr('used'),
                        value: FileSizeFormatter.format(diskInfo.usedSpace),
                        dotColor: accent,
                        valueColor: labelColor,
                        secondaryColor: secondaryLabel,
                      ),
                      const SizedBox(height: 14),
                      _InfoTile(
                        label: tr('free_space'),
                        value: FileSizeFormatter.format(diskInfo.freeSpace),
                        dotColor: _green,
                        valueColor: labelColor,
                        secondaryColor: secondaryLabel,
                      ),
                      const SizedBox(height: 24),

                      // Progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: SizedBox(
                          height: 10,
                          child: Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: freeColor,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                              FractionallySizedBox(
                                widthFactor: math.min(pct, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        accent,
                                        accent.withValues(alpha: 0.75),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final Color dotColor;
  final Color valueColor;
  final Color secondaryColor;

  const _InfoTile({
    required this.label,
    required this.value,
    required this.dotColor,
    required this.valueColor,
    required this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: dotColor,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: secondaryColor,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}
