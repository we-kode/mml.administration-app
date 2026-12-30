import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/list_pill.dart';
import 'package:mml_admin/components/common/progress_ring.dart';
import 'package:mml_admin/extensions/upload/upload_error.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/upload/upload_item.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_status_colors.dart';
import 'package:mml_admin/types/upload/upload_state.dart';

/// A file of the upload queue in the list of uploads with its progress, its
/// state and the reason, why it was not uploaded.
class UploadListItem extends ModelBase {
  /// The shown file.
  final UploadItem item;

  /// Initializes the item.
  UploadListItem(this.item) : super(isDeletable: false);

  @override
  String getDisplayDescription() => item.name;

  @override
  dynamic getIdentifier() => item.path;

  @override
  String? getSubtitle(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return item.errors.isEmpty
        ? item.path
        : item.errors.map(locales.uploadError).join(' · ');
  }

  @override
  bool get framedAvatar => false;

  @override
  Widget? getAvatar(BuildContext context) => item.state == UploadState.uploading
      ? Center(child: ProgressRing(value: item.progress))
      : null;

  @override
  Icon? getPrefixIcon(BuildContext context) {
    var (icon, color) = _style(context);
    return Icon(icon, fill: 1, color: color);
  }

  @override
  Widget? getMetadataWidget(BuildContext context) {
    var (icon, color) = _style(context);
    var (fill, text) = _colors(context);
    return ListPill(
      text: AppLocalizations.of(context)!.uploadState(item.state),
      icon: Icon(icon, size: WkdSpace.s4, fill: 1, color: text ?? color),
      color: fill,
      textColor: text,
    );
  }

  (IconData, Color) _style(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    var status = Theme.of(context).extension<WkdStatusColors>()!;
    return switch (item.state) {
      UploadState.done => (Symbols.check_circle, status.success),
      UploadState.invalid => (Symbols.warning, status.warning),
      UploadState.failed => (Symbols.error, colors.error),
      UploadState.cancelled => (Symbols.block, colors.onSurfaceVariant),
      UploadState.uploading => (Symbols.upload, colors.primary),
      _ => (Symbols.schedule, colors.onSurfaceVariant),
    };
  }

  (Color?, Color?) _colors(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    var status = Theme.of(context).extension<WkdStatusColors>()!;
    return switch (item.state) {
      UploadState.done => (status.successContainer, status.onSuccessContainer),
      UploadState.invalid => (
        status.warningContainer,
        status.onWarningContainer,
      ),
      UploadState.failed => (colors.errorContainer, colors.onErrorContainer),
      _ => (null, null),
    };
  }
}
