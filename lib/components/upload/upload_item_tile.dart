import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/upload/upload_error.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/upload/upload_item.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_status_colors.dart';
import 'package:mml_admin/types/upload/upload_state.dart';

/// Row of a file in the upload queue with its progress and its state, which
/// names the reasons, why the file was not uploaded.
class UploadItemTile extends StatelessWidget {
  /// The shown file.
  final UploadItem item;

  /// Initializes the row.
  const UploadItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var uploading = item.state == UploadState.uploading;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: WkdSpace.s4,
        vertical: WkdSpace.s2,
      ),
      child: Row(
        spacing: WkdSpace.s3,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: WkdSpace.s1,
              children: [
                Tooltip(
                  message: item.path,
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                LinearProgressIndicator(
                  value: item.state.finished ? 1 : item.progress,
                  borderRadius: BorderRadius.circular(WkdShape.full),
                  color: item.state == UploadState.done || uploading
                      ? null
                      : theme.colorScheme.outlineVariant,
                ),
              ],
            ),
          ),
          uploading
              ? Text(
                  '${(item.progress * 100).round()} %',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              : _state(context),
        ],
      ),
    );
  }

  /// Creates the chip of the state with the first reason, why the file was
  /// not uploaded. The tooltip names all reasons.
  Widget _state(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    var colors = theme.colorScheme;
    var status = theme.extension<WkdStatusColors>()!;
    var (icon, background, foreground) = switch (item.state) {
      UploadState.done => (
        Symbols.check_circle,
        status.successContainer,
        status.onSuccessContainer,
      ),
      UploadState.invalid => (
        Symbols.warning,
        status.warningContainer,
        status.onWarningContainer,
      ),
      UploadState.failed => (
        Symbols.error,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
      UploadState.cancelled => (
        Symbols.block,
        colors.surfaceContainerHigh,
        colors.onSurfaceVariant,
      ),
      _ => (
        Symbols.schedule,
        colors.surfaceContainerHigh,
        colors.onSurfaceVariant,
      ),
    };
    var text = item.errors.isEmpty
        ? locales.uploadState(item.state)
        : locales.uploadError(item.errors.first);
    return Tooltip(
      message: [
        locales.uploadState(item.state),
        for (var error in item.errors) locales.uploadError(error),
      ].join('\n'),
      child: Container(
        constraints: const BoxConstraints(maxWidth: WkdSpace.s4 * 14),
        padding: const EdgeInsets.symmetric(
          horizontal: WkdSpace.s2,
          vertical: WkdSpace.s1 / 2,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(WkdShape.extraSmall),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: WkdSpace.s1,
          children: [
            Icon(icon, size: WkdSpace.s4, fill: 1, color: foreground),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
