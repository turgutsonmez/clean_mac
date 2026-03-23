import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clean_mac/core/l10n/app_localizations.dart';
import 'package:clean_mac/core/utils/file_size_formatter.dart';
import 'package:clean_mac/core/widgets/risk_badge.dart';
import 'package:clean_mac/core/widgets/confirm_delete_dialog.dart';
import 'package:clean_mac/features/smart_clean/presentation/bloc/smart_clean_bloc.dart';
import 'package:clean_mac/features/smart_clean/presentation/bloc/smart_clean_event.dart';
import 'package:clean_mac/features/smart_clean/presentation/bloc/smart_clean_state.dart';
import 'package:clean_mac/features/smart_clean/domain/entities/cleanable_item.dart';
import 'package:macos_ui/macos_ui.dart';

class SmartCleanPage extends StatefulWidget {
  const SmartCleanPage({super.key});

  @override
  State<SmartCleanPage> createState() => _SmartCleanPageState();
}

class _SmartCleanPageState extends State<SmartCleanPage> {
  final Set<int> _expandedItems = {};

  bool _isDark(BuildContext context) =>
      MacosTheme.of(context).brightness == Brightness.dark;

  Color _bgColor(BuildContext context) =>
      _isDark(context) ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F7);

  Color _cardColor(BuildContext context) =>
      _isDark(context) ? const Color(0xFF2A2A2C) : Colors.white;

  Color _subItemBg(BuildContext context) =>
      _isDark(context) ? const Color(0xFF222224) : const Color(0xFFF0F0F3);

  Color _textPrimary(BuildContext context) =>
      _isDark(context) ? const Color(0xFFE5E5E7) : const Color(0xFF1D1D1F);

  Color _textSecondary(BuildContext context) =>
      _isDark(context) ? const Color(0xFF98989D) : const Color(0xFF86868B);

  static const _blue = Color(0xFF0A84FF);
  static const _green = Color(0xFF30D158);
  static const _red = Color(0xFFFF453A);
  static const _orange = Color(0xFFFF9F0A);

  BoxDecoration _cardDecoration(BuildContext context, {bool selected = false}) {
    return BoxDecoration(
      color: selected
          ? (_isDark(context)
              ? _blue.withValues(alpha: 0.08)
              : _blue.withValues(alpha: 0.04))
          : _cardColor(context),
      borderRadius: BorderRadius.circular(16),
      border: selected
          ? Border.all(color: _blue.withValues(alpha: 0.35), width: 1.5)
          : Border.all(
              color: _isDark(context)
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.black.withValues(alpha: 0.04),
            ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 20,
          spreadRadius: 0,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SmartCleanBloc, SmartCleanState>(
      listener: (context, state) {
        if (state is SmartCleanDeleted) {
          context.read<SmartCleanBloc>().add(ScanItems());
        }
      },
      builder: (context, state) {
        return Container(
          color: _bgColor(context),
          child: _buildState(context, state),
        );
      },
    );
  }

  Widget _buildState(BuildContext context, SmartCleanState state) {
    if (state is SmartCleanInitial) {
      context.read<SmartCleanBloc>().add(ScanItems());
      return _buildCenteredStatus(
        context,
        icon: Icons.hourglass_empty_rounded,
        iconColor: _blue,
        spinning: true,
      );
    }

    if (state is SmartCleanScanning) {
      return _buildCenteredStatus(
        context,
        icon: Icons.search_rounded,
        iconColor: _blue,
        label: tr('scanning_cleanable'),
        spinning: true,
      );
    }

    if (state is SmartCleanDeleting || state is SmartCleanDeleted) {
      return _buildCenteredStatus(
        context,
        icon: Icons.cleaning_services_rounded,
        iconColor: _orange,
        label: (state is SmartCleanDeleting)
            ? state.message
            : tr('scanning_cleanable'),
        spinning: true,
      );
    }

    if (state is SmartCleanError) {
      return _buildCenteredStatus(
        context,
        icon: Icons.error_outline_rounded,
        iconColor: _red,
        label: state.message,
        action: _ActionButton(
          label: tr('retry'),
          icon: Icons.refresh_rounded,
          color: _blue,
          isDark: _isDark(context),
          onPressed: () => context.read<SmartCleanBloc>().add(ScanItems()),
        ),
      );
    }

    if (state is SmartCleanLoaded) {
      return _buildContent(context, state);
    }

    return const SizedBox.shrink();
  }

  Widget _buildCenteredStatus(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    String? label,
    bool spinning = false,
    Widget? action,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (spinning)
            SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(iconColor),
              ),
            )
          else
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: iconColor),
            ),
          if (label != null) ...[
            const SizedBox(height: 20),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: _textSecondary(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: 20),
            action,
          ],
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, SmartCleanLoaded state) {
    return Column(
      children: [
        _buildHeader(context, state),
        Expanded(
          child: state.items.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                  itemCount: state.items.length,
                  itemBuilder: (context, index) =>
                      _buildItemCard(context, state.items[index], index),
                ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, SmartCleanLoaded state) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            children: [
              Text(
                tr('smart_clean'),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: _textPrimary(context),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: _blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  FileSizeFormatter.format(state.totalCleanableSize),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _blue,
                  ),
                ),
              ),
              const Spacer(),
              _ActionButton(
                label: tr('rescan'),
                icon: Icons.refresh_rounded,
                color: _textSecondary(context),
                isDark: _isDark(context),
                onPressed: () =>
                    context.read<SmartCleanBloc>().add(ScanItems()),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            tr('total_cleanable'),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: _textSecondary(context),
            ),
          ),
          const SizedBox(height: 20),
          // Action buttons row
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _ActionButton(
                label: tr('select_safe'),
                icon: Icons.check_circle_outline_rounded,
                color: _green,
                isDark: _isDark(context),
                onPressed: () =>
                    context.read<SmartCleanBloc>().add(SelectAllSafe()),
              ),
              _ActionButton(
                label: tr('deselect_all'),
                icon: Icons.deselect_rounded,
                color: _textSecondary(context),
                isDark: _isDark(context),
                onPressed: () =>
                    context.read<SmartCleanBloc>().add(DeselectAll()),
              ),
              if (state.selectedSize > 0) ...[
                const SizedBox(width: 4),
                Container(
                  height: 28,
                  width: 1,
                  color: _isDark(context)
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.black.withValues(alpha: 0.08),
                ),
                const SizedBox(width: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: _blue.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${tr('selected_colon')} ${FileSizeFormatter.format(state.selectedSize)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _blue,
                    ),
                  ),
                ),
                _ActionButton(
                  label: tr('move_to_trash'),
                  icon: Icons.delete_outline_rounded,
                  color: _orange,
                  isDark: _isDark(context),
                  onPressed: () => _confirmDelete(context, state, true),
                ),
                _ActionButton(
                  label: tr('delete_permanently'),
                  icon: Icons.delete_forever_rounded,
                  color: _red,
                  isDark: _isDark(context),
                  onPressed: () => _confirmDelete(context, state, false),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              size: 44,
              color: _green,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            tr('nothing_to_clean'),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: _textPrimary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, CleanableItem item, int index) {
    final isExpanded = _expandedItems.contains(index);
    final hasSubItems = item.subItems.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: _cardDecoration(context, selected: item.isSelected),
        child: Column(
          children: [
            // Main item row
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                hoverColor: _isDark(context)
                    ? Colors.white.withValues(alpha: 0.03)
                    : Colors.black.withValues(alpha: 0.02),
                onTap: () {
                  if (hasSubItems) {
                    setState(() {
                      if (isExpanded) {
                        _expandedItems.remove(index);
                      } else {
                        _expandedItems.add(index);
                      }
                    });
                  } else {
                    context
                        .read<SmartCleanBloc>()
                        .add(ToggleItemSelection(index));
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      // Custom checkbox
                      _buildCheckbox(
                        context,
                        value: item.isSelected,
                        onChanged: () => context
                            .read<SmartCleanBloc>()
                            .add(ToggleItemSelection(index)),
                      ),
                      const SizedBox(width: 14),
                      // Item info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    item.name,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: _textPrimary(context),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                RiskBadge(riskLevel: item.riskLevel),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.description,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: _textSecondary(context),
                                height: 1.4,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Size
                      Text(
                        FileSizeFormatter.format(item.sizeInBytes),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary(context),
                        ),
                      ),
                      if (hasSubItems) ...[
                        const SizedBox(width: 8),
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: _textSecondary(context),
                            size: 22,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            // Sub-items
            AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity),
              secondChild: _buildSubItems(context, item, index),
              crossFadeState: isExpanded && hasSubItems
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
              sizeCurve: Curves.easeOut,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubItems(
      BuildContext context, CleanableItem item, int parentIndex) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _subItemBg(context),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Column(
        children: [
          Divider(
            height: 1,
            color: _isDark(context)
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.05),
          ),
          ...List.generate(item.subItems.length, (subIndex) {
            final sub = item.subItems[subIndex];
            final isLast = subIndex == item.subItems.length - 1;
            return Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: isLast
                    ? const BorderRadius.only(
                        bottomLeft: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      )
                    : BorderRadius.zero,
                hoverColor: _isDark(context)
                    ? Colors.white.withValues(alpha: 0.03)
                    : Colors.black.withValues(alpha: 0.02),
                onTap: () => context.read<SmartCleanBloc>().add(
                      ToggleSubItemSelection(parentIndex, subIndex),
                    ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                  child: Row(
                    children: [
                      const SizedBox(width: 36),
                      _buildCheckbox(
                        context,
                        value: sub.isSelected,
                        small: true,
                        onChanged: () => context.read<SmartCleanBloc>().add(
                              ToggleSubItemSelection(parentIndex, subIndex),
                            ),
                      ),
                      const SizedBox(width: 10),
                      Icon(
                        Icons.folder_outlined,
                        size: 16,
                        color: _textSecondary(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          sub.name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: _textPrimary(context),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        FileSizeFormatter.format(sub.sizeInBytes),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: _textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCheckbox(
    BuildContext context, {
    required bool value,
    required VoidCallback onChanged,
    bool small = false,
  }) {
    final size = small ? 18.0 : 22.0;
    return GestureDetector(
      onTap: onChanged,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: value ? _blue : Colors.transparent,
          borderRadius: BorderRadius.circular(small ? 5 : 6),
          border: value
              ? null
              : Border.all(
                  color: _isDark(context)
                      ? Colors.white.withValues(alpha: 0.25)
                      : Colors.black.withValues(alpha: 0.2),
                  width: 1.5,
                ),
        ),
        child: value
            ? Icon(
                Icons.check_rounded,
                size: small ? 14 : 16,
                color: Colors.white,
              )
            : null,
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    SmartCleanLoaded state,
    bool moveToTrash,
  ) async {
    final paths = <String>[];
    for (final item in state.items) {
      if (item.isSelected && item.subItems.isEmpty) {
        paths.add(item.path);
      } else {
        for (final sub in item.subItems) {
          if (sub.isSelected) paths.add(sub.path);
        }
      }
    }

    final confirmed = await ConfirmDeleteDialog.show(
      context,
      paths: paths,
      totalSize: state.selectedSize,
      moveToTrash: moveToTrash,
    );

    if (confirmed && context.mounted) {
      context
          .read<SmartCleanBloc>()
          .add(DeleteSelected(moveToTrash: moveToTrash));
    }
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isDark;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.isDark,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        hoverColor: color.withValues(alpha: 0.08),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: color.withValues(alpha: isDark ? 0.12 : 0.08),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
