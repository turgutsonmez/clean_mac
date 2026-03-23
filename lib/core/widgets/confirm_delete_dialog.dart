import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:clean_mac/core/l10n/app_localizations.dart';
import 'package:clean_mac/core/utils/file_size_formatter.dart';

class ConfirmDeleteDialog extends StatelessWidget {
  final List<String> paths;
  final int totalSize;
  final bool moveToTrash;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const ConfirmDeleteDialog({
    super.key,
    required this.paths,
    required this.totalSize,
    required this.moveToTrash,
    required this.onConfirm,
    required this.onCancel,
  });

  static Future<bool> show(
    BuildContext context, {
    required List<String> paths,
    required int totalSize,
    bool moveToTrash = true,
  }) async {
    bool confirmed = false;
    await showMacosAlertDialog(
      context: context,
      builder: (context) => MacosAlertDialog(
        appIcon: Icon(
          moveToTrash ? Icons.delete_outline : Icons.delete_forever,
          size: 56,
          color: moveToTrash ? const Color(0xFFFF9500) : const Color(0xFFFF3B30),
        ),
        title: Text(
          moveToTrash ? tr('confirm_trash') : tr('confirm_delete'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        message: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${paths.length} ${tr('selected')} (${FileSizeFormatter.format(totalSize)}) '
              '${moveToTrash ? tr('items_will_trash') : tr('items_will_delete')}.',
            ),
            const SizedBox(height: 8),
            if (!moveToTrash)
              Text(
                tr('cannot_undo'),
                style: const TextStyle(
                  color: Color(0xFFFF3B30),
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (paths.length <= 5) ...[
              const SizedBox(height: 12),
              ...paths.map((p) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  p.replaceFirst(RegExp(r'^/Users/[^/]+'), '~'),
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              )),
            ],
          ],
        ),
        primaryButton: PushButton(
          controlSize: ControlSize.large,
          color: moveToTrash ? null : const Color(0xFFFF3B30),
          onPressed: () {
            confirmed = true;
            Navigator.of(context).pop();
          },
          child: Text(moveToTrash ? tr('confirm_trash') : tr('delete_permanently')),
        ),
        secondaryButton: PushButton(
          controlSize: ControlSize.large,
          secondary: true,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(tr('cancel')),
        ),
      ),
    );
    return confirmed;
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
