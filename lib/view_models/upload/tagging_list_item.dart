import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/progress_ring.dart';
import 'package:mml_admin/components/lists/list_pill.dart';
import 'package:mml_admin/extensions/upload/upload_error.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/upload/tagging_file.dart';
import 'package:mml_admin/services/upload/upload.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_status_colors.dart';
import 'package:mml_admin/types/upload/tagging_state.dart';

/// A raw file in the list of a tagging session with its state.
class TaggingListItem extends ModelBase {
  /// The shown file.
  final TaggingFile file;

  /// Initializes the item.
  TaggingListItem(this.file) : super(isDeletable: false);

  /// Only processed files have an action for several items.
  @override
  bool get isSelectable => file.state == TaggingState.done;

  @override
  String getDisplayDescription() => file.name;

  @override
  dynamic getIdentifier() => file.path;

  @override
  String? getSubtitle(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var material = MaterialLocalizations.of(context);
    var errors = file.upload?.errors ?? const [];
    return file.state == TaggingState.failed && errors.isNotEmpty
        ? errors.map(locales.uploadError).join(' · ')
        : '${material.formatShortDate(file.modified)} · '
              '${material.formatDecimal((file.size / _megabyte).ceil())} MB';
  }

  @override
  bool get framedAvatar => false;

  @override
  Widget? getAvatar(BuildContext context) =>
      file.state == TaggingState.uploading
      ? ListenableBuilder(
          listenable: UploadService.getInstance(),
          builder: (context, _) =>
              Center(child: ProgressRing(value: file.upload!.progress)),
        )
      : null;

  @override
  Icon? getPrefixIcon(BuildContext context) {
    var (icon, color) = _style(context);
    return Icon(
      icon,
      fill: file.state == TaggingState.open ? 0 : 1,
      color: color,
    );
  }

  @override
  Widget? getMetadataWidget(BuildContext context) => ListenableBuilder(
    listenable: UploadService.getInstance(),
    builder: (context, _) => _state(context),
  );

  Widget _state(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var colors = Theme.of(context).colorScheme;
    var status = Theme.of(context).extension<WkdStatusColors>()!;
    var (icon, color) = _style(context);
    var (text, fill, textColor) = switch (file.state) {
      TaggingState.open => (locales.taggingStateOpen, null, null),
      TaggingState.uploading => (
        locales.uploadState(file.upload!.state),
        null,
        null,
      ),
      TaggingState.done => (
        locales.taggingStateDone,
        status.successContainer,
        status.onSuccessContainer,
      ),
      TaggingState.failed => (
        locales.uploadState(file.upload!.state),
        colors.errorContainer,
        colors.onErrorContainer,
      ),
    };
    return ListPill(
      text: text,
      icon: Icon(icon, size: WkdSpace.s4, fill: 1, color: textColor ?? color),
      color: fill,
      textColor: textColor,
    );
  }

  (IconData, Color) _style(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    return switch (file.state) {
      TaggingState.open => (Symbols.audio_file, colors.onSurfaceVariant),
      TaggingState.uploading => (Symbols.upload, colors.primary),
      TaggingState.done => (
        Symbols.check_circle,
        Theme.of(context).extension<WkdStatusColors>()!.success,
      ),
      TaggingState.failed => (Symbols.error, colors.error),
    };
  }
}

const int _megabyte = 1024 * 1024;
