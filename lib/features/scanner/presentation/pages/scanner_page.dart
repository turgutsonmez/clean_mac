import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:clean_mac/core/l10n/app_localizations.dart';
import 'package:clean_mac/core/utils/file_size_formatter.dart';
import 'package:clean_mac/core/theme/app_theme.dart';
import 'package:clean_mac/features/scanner/presentation/bloc/scanner_bloc.dart';
import 'package:clean_mac/features/scanner/presentation/bloc/scanner_event.dart';
import 'package:clean_mac/features/scanner/presentation/bloc/scanner_state.dart';
import 'package:clean_mac/features/scanner/domain/entities/scanned_item.dart';

class ScannerPage extends StatelessWidget {
  const ScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark =
        MacosTheme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F7);

    return Container(
      color: bgColor,
      child: BlocBuilder<ScannerBloc, ScannerState>(
        builder: (context, state) {
          if (state is ScannerInitial) {
            final home = Platform.environment['HOME'] ?? '/Users';
            context.read<ScannerBloc>().add(StartScan(home));
            return _buildLoadingState(isDark);
          }

          if (state is ScannerLoading) {
            return _buildLoadingState(isDark);
          }

          if (state is ScannerError) {
            return _buildErrorState(state.message, isDark);
          }

          if (state is ScannerLoaded) {
            return _buildContent(context, state, isDark);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildLoadingState(bool isDark) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: const Color(0xFF0A84FF),
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.06),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            tr('scanning_folder'),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message, bool isDark) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        margin: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFFF453A).withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.error_outline,
                  color: Color(0xFFFF453A), size: 24),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
      BuildContext context, ScannerLoaded state, bool isDark) {
    final totalSize =
        state.items.fold<int>(0, (sum, item) => sum + item.sizeInBytes);
    final cardColor = isDark ? const Color(0xFF2A2A2A) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF1D1D1F);
    final textSecondary =
        isDark ? Colors.white60 : const Color(0xFF86868B);

    return Column(
      children: [
        // Header card
        Container(
          margin: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title row
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF0A84FF), Color(0xFF5E5CE6)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.pie_chart_rounded,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    tr('disk_scanner'),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A84FF).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${tr('total_colon')} ${FileSizeFormatter.format(totalSize)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0A84FF),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Path breadcrumb bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : const Color(0xFFF5F5F7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    if (state.canGoBack)
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => context
                              .read<ScannerBloc>()
                              .add(NavigateBack()),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.1)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(7),
                              boxShadow: [
                                if (!isDark)
                                  BoxShadow(
                                    color: Colors.black
                                        .withValues(alpha: 0.06),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                              ],
                            ),
                            child: Icon(
                              Icons.chevron_left_rounded,
                              size: 18,
                              color: textSecondary,
                            ),
                          ),
                        ),
                      ),
                    if (state.canGoBack) const SizedBox(width: 8),
                    Icon(Icons.folder_rounded,
                        size: 16, color: const Color(0xFF0A84FF)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.currentPath
                            .replaceFirst(RegExp(r'^/Users/[^/]+'), '~'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'SF Mono',
                          color: textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Stacked bar chart
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  height: 24,
                  child: Row(
                    children: List.generate(
                      state.items.length.clamp(0, 15),
                      (i) {
                        final ratio = totalSize > 0
                            ? state.items[i].sizeInBytes / totalSize
                            : 0.0;
                        if (ratio < 0.005) return const SizedBox.shrink();
                        return Expanded(
                          flex: (ratio * 1000).toInt(),
                          child: Tooltip(
                            message:
                                '${state.items[i].name}: ${FileSizeFormatter.format(state.items[i].sizeInBytes)}',
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 0.5),
                              decoration: BoxDecoration(
                                color: AppTheme.categoryColors[
                                    i % AppTheme.categoryColors.length],
                                borderRadius: i == 0
                                    ? const BorderRadius.only(
                                        topLeft: Radius.circular(6),
                                        bottomLeft: Radius.circular(6),
                                      )
                                    : i ==
                                            state.items.length
                                                    .clamp(0, 15) -
                                                1
                                        ? const BorderRadius.only(
                                            topRight: Radius.circular(6),
                                            bottomRight:
                                                Radius.circular(6),
                                          )
                                        : null,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // List of items
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color:
                      Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: state.items.length,
                itemBuilder: (context, index) => _buildItem(
                  context,
                  state.items[index],
                  index,
                  totalSize,
                  isDark,
                  textPrimary,
                  textSecondary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildItem(
    BuildContext context,
    ScannedItem item,
    int index,
    int totalSize,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    final ratio = totalSize > 0 ? item.sizeInBytes / totalSize : 0.0;
    final barColor =
        AppTheme.categoryColors[index % AppTheme.categoryColors.length];

    return MouseRegion(
      cursor: item.isDirectory
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: item.isDirectory
            ? () => context
                .read<ScannerBloc>()
                .add(NavigateToDirectory(item.path))
            : null,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              // Icon in colored circle
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: (item.isDirectory
                          ? const Color(0xFF0A84FF)
                          : barColor)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  item.isDirectory
                      ? Icons.folder_rounded
                      : Icons.insert_drive_file_rounded,
                  size: 18,
                  color:
                      item.isDirectory ? const Color(0xFF0A84FF) : barColor,
                ),
              ),
              const SizedBox(width: 14),
              // Name and progress bar
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: SizedBox(
                        height: 6,
                        child: LinearProgressIndicator(
                          value: ratio,
                          backgroundColor: isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : const Color(0xFFF0F0F2),
                          valueColor:
                              AlwaysStoppedAnimation(barColor),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Percentage
              SizedBox(
                width: 48,
                child: Text(
                  '${(ratio * 100).toStringAsFixed(1)}%',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Size
              SizedBox(
                width: 80,
                child: Text(
                  FileSizeFormatter.format(item.sizeInBytes),
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ),
              if (item.isDirectory) ...[
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded,
                    size: 20, color: textSecondary),
              ] else
                const SizedBox(width: 24),
            ],
          ),
        ),
      ),
    );
  }
}
