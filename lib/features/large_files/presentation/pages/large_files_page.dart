import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:clean_mac/core/l10n/app_localizations.dart';
import 'package:clean_mac/core/utils/file_size_formatter.dart';
import 'package:clean_mac/core/widgets/confirm_delete_dialog.dart';
import 'package:clean_mac/features/large_files/presentation/bloc/large_files_bloc.dart';
import 'package:clean_mac/features/large_files/presentation/bloc/large_files_event.dart';
import 'package:clean_mac/features/large_files/presentation/bloc/large_files_state.dart';
import 'package:clean_mac/features/large_files/domain/entities/large_file.dart';

class LargeFilesPage extends StatefulWidget {
  const LargeFilesPage({super.key});

  @override
  State<LargeFilesPage> createState() => _LargeFilesPageState();
}

class _LargeFilesPageState extends State<LargeFilesPage> {
  int _minSizeMB = 100;

  @override
  Widget build(BuildContext context) {
    final isDark =
        MacosTheme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F7);

    return Container(
      color: bgColor,
      child: BlocConsumer<LargeFilesBloc, LargeFilesState>(
        listener: (context, state) {
          if (state is LargeFilesDeleted) {
            context
                .read<LargeFilesBloc>()
                .add(SearchLargeFiles(minSizeMB: _minSizeMB));
          }
        },
        builder: (context, state) {
          if (state is LargeFilesInitial) {
            context
                .read<LargeFilesBloc>()
                .add(SearchLargeFiles(minSizeMB: _minSizeMB));
            return _buildLoadingState(isDark, tr('searching_large'));
          }

          if (state is LargeFilesSearching) {
            return _buildLoadingState(isDark, tr('searching_large'));
          }

          if (state is LargeFilesDeleting || state is LargeFilesDeleted) {
            return _buildLoadingState(isDark, tr('deleting_files'));
          }

          if (state is LargeFilesError) {
            return _buildErrorState(state.message, isDark);
          }

          if (state is LargeFilesLoaded) {
            return _buildContent(context, state, isDark);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildLoadingState(bool isDark, String message) {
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
            message,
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
      BuildContext context, LargeFilesLoaded state, bool isDark) {
    final cardColor = isDark ? const Color(0xFF2A2A2A) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF1D1D1F);
    final textSecondary =
        isDark ? Colors.white60 : const Color(0xFF86868B);
    final shadowAlpha = isDark ? 0.2 : 0.05;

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
                color: Colors.black.withValues(alpha: shadowAlpha),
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
                        colors: [Color(0xFFFF9F0A), Color(0xFFFF453A)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.storage_rounded,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    tr('large_files'),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${state.files.length} ${tr('files_found')}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // Size filter segmented control
              Row(
                children: [
                  Text(
                    tr('min_size'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: textSecondary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : const Color(0xFFF0F0F2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _SizeChip(
                          label: '50 MB',
                          isSelected: _minSizeMB == 50,
                          isDark: isDark,
                          onTap: () => _changeMinSize(context, 50),
                        ),
                        _SizeChip(
                          label: '100 MB',
                          isSelected: _minSizeMB == 100,
                          isDark: isDark,
                          onTap: () => _changeMinSize(context, 100),
                        ),
                        _SizeChip(
                          label: '500 MB',
                          isSelected: _minSizeMB == 500,
                          isDark: isDark,
                          onTap: () => _changeMinSize(context, 500),
                        ),
                        _SizeChip(
                          label: '1 GB',
                          isSelected: _minSizeMB == 1024,
                          isDark: isDark,
                          onTap: () => _changeMinSize(context, 1024),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // Selection action bar
              if (state.selectedCount > 0) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A84FF).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          const Color(0xFF0A84FF).withValues(alpha: 0.15),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: Color(0xFF0A84FF), size: 18),
                      const SizedBox(width: 8),
                      Text(
                        '${state.selectedCount} ${tr('selected')} (${FileSizeFormatter.format(state.selectedSize)})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0A84FF),
                        ),
                      ),
                      const Spacer(),
                      _ActionButton(
                        icon: Icons.deselect_rounded,
                        label: tr('deselect_all'),
                        color: textSecondary,
                        isDark: isDark,
                        onTap: () => context
                            .read<LargeFilesBloc>()
                            .add(DeselectAllFiles()),
                      ),
                      const SizedBox(width: 8),
                      _ActionButton(
                        icon: Icons.delete_outline_rounded,
                        label: tr('to_trash'),
                        color: const Color(0xFFFF9F0A),
                        isDark: isDark,
                        onTap: () => _confirmDelete(context, state, true),
                      ),
                      const SizedBox(width: 8),
                      _ActionButton(
                        icon: Icons.delete_forever_rounded,
                        label: tr('delete_permanently'),
                        color: const Color(0xFFFF453A),
                        isDark: isDark,
                        onTap: () =>
                            _confirmDelete(context, state, false),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        // File list
        Expanded(
          child: state.files.isEmpty
              ? _buildEmptyState(isDark, textSecondary)
              : Container(
                  margin: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withValues(alpha: shadowAlpha),
                        blurRadius: 12,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: state.files.length,
                      itemBuilder: (context, index) => _buildFileRow(
                        context,
                        state.files[index],
                        index,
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

  Widget _buildEmptyState(bool isDark, Color textSecondary) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : const Color(0xFFF0F0F2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_circle_outline_rounded,
                size: 28, color: const Color(0xFF30D158)),
          ),
          const SizedBox(height: 16),
          Text(
            tr('no_files_found'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileRow(
    BuildContext context,
    LargeFile file,
    int index,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    final iconInfo = _getFileIconInfo(file.extension);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () =>
            context.read<LargeFilesBloc>().add(ToggleFileSelection(index)),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: file.isSelected
                ? const Color(0xFF0A84FF).withValues(alpha: isDark ? 0.15 : 0.06)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              // Checkbox
              GestureDetector(
                onTap: () => context
                    .read<LargeFilesBloc>()
                    .add(ToggleFileSelection(index)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: file.isSelected
                        ? const Color(0xFF0A84FF)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: file.isSelected
                          ? const Color(0xFF0A84FF)
                          : (isDark
                              ? Colors.white.withValues(alpha: 0.3)
                              : Colors.black.withValues(alpha: 0.2)),
                      width: 1.5,
                    ),
                  ),
                  child: file.isSelected
                      ? const Icon(Icons.check_rounded,
                          size: 16, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              // File icon in colored container
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconInfo.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(iconInfo.icon, size: 18, color: iconInfo.color),
              ),
              const SizedBox(width: 14),
              // File name and path
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file.name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      file.path.replaceFirst(
                          RegExp(r'^/Users/[^/]+'), '~'),
                      style: TextStyle(
                        fontSize: 11,
                        color: textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Extension badge
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : const Color(0xFFF0F0F2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  file.extension.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // File size
              SizedBox(
                width: 80,
                child: Text(
                  FileSizeFormatter.format(file.sizeInBytes),
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _FileIconInfo _getFileIconInfo(String ext) {
    switch (ext.toLowerCase()) {
      case 'mp4':
      case 'mov':
      case 'avi':
      case 'mkv':
        return _FileIconInfo(Icons.movie_rounded, const Color(0xFFFF453A));
      case 'dmg':
      case 'pkg':
      case 'app':
        return _FileIconInfo(
            Icons.apps_rounded, const Color(0xFF5856D6));
      case 'zip':
      case 'rar':
      case 'tar':
      case 'gz':
        return _FileIconInfo(
            Icons.archive_rounded, const Color(0xFFFF9F0A));
      case 'iso':
      case 'img':
        return _FileIconInfo(
            Icons.disc_full_rounded, const Color(0xFF8E8E93));
      default:
        return _FileIconInfo(
            Icons.insert_drive_file_rounded, const Color(0xFF0A84FF));
    }
  }

  void _changeMinSize(BuildContext context, int sizeMB) {
    setState(() => _minSizeMB = sizeMB);
    context
        .read<LargeFilesBloc>()
        .add(SearchLargeFiles(minSizeMB: sizeMB));
  }

  Future<void> _confirmDelete(
    BuildContext context,
    LargeFilesLoaded state,
    bool moveToTrash,
  ) async {
    final selectedFiles = state.files.where((f) => f.isSelected).toList();
    final confirmed = await ConfirmDeleteDialog.show(
      context,
      paths: selectedFiles.map((f) => f.path).toList(),
      totalSize: state.selectedSize,
      moveToTrash: moveToTrash,
    );

    if (confirmed && context.mounted) {
      context
          .read<LargeFilesBloc>()
          .add(DeleteSelectedFiles(moveToTrash: moveToTrash));
    }
  }
}

class _FileIconInfo {
  final IconData icon;
  final Color color;
  const _FileIconInfo(this.icon, this.color);
}

class _SizeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _SizeChip({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF0A84FF)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color:
                          const Color(0xFF0A84FF).withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? Colors.white
                  : (isDark ? Colors.white60 : const Color(0xFF86868B)),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.15 : 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
