import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/backup/backup_file_dialog.dart';
import 'package:mml_admin/components/common/inline_status.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/extensions/backup/backup_display.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/backup/record_backup.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/backup/backup_file_state.dart';
import 'package:mml_admin/types/backup/record_backup_state.dart';
import 'package:mml_admin/types/common/inline_status_kind.dart';
import 'package:mml_admin/view_models/records/record_backup.dart';

/// Section of the form of a record with its file in the backup. A new path or a
/// chosen file is saved with the record.
class RecordBackupView extends StatelessWidget {
  /// View model of the backup, which must be loaded.
  final RecordBackupViewModel viewModel;

  /// Initializes the view.
  const RecordBackupView({super.key, required this.viewModel});

  Future<void> _choose(BuildContext context) async {
    var path = viewModel.path.text;
    var chosen = await showDialog<String>(
      context: context,
      builder: (_) => BackupFileDialog(
        folder: path.contains('/')
            ? path.substring(0, path.lastIndexOf('/'))
            : '',
        service: viewModel.service,
      ),
    );
    if (chosen != null) {
      viewModel.choose(chosen);
      if (context.mounted) {
        FormPane.markChanged(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) {
      var locales = AppLocalizations.of(context)!;
      var backup = viewModel.backup;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: WkdSpace.s4,
        children: [
          WkdSwitchTile(
            contentPadding: EdgeInsets.zero,
            title: Text(locales.backupUpload),
            subtitle: Text(
              backup.isLinked && !viewModel.enabled
                  ? locales.backupUnlinkInfo
                  : locales.backupRecordInfo,
            ),
            value: viewModel.enabled,
            onChanged: viewModel.canEdit ? viewModel.toggle : null,
          ),
          if (viewModel.enabled) ...[
            _pathField(context, locales),
            if (viewModel.isExisting)
              InlineStatus(
                text: locales.backupReplacesTags,
                kind: InlineStatusKind.warning,
              )
            else if (backup.isLinked) ...[
              _statusRow(locales, backup),
              if (!backup.matchesRule &&
                  backup.fileState == BackupFileState.linked)
                _row(
                  InlineStatus(
                    text: locales.backupRulePath(backup.rulePath),
                    kind: InlineStatusKind.info,
                  ),
                  locales.backupRename,
                  viewModel.rename,
                ),
            ],
          ],
        ],
      );
    },
  );

  Widget _pathField(BuildContext context, AppLocalizations locales) {
    var isLinked = viewModel.backup.isLinked;
    return TextFormField(
      controller: viewModel.path,
      readOnly: isLinked || !viewModel.canEdit,
      decoration: InputDecoration(
        labelText: isLinked ? locales.backupPath : locales.backupPath.required,
        suffixIcon: !viewModel.canEdit
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (viewModel.hasOtherPath)
                    IconButton(
                      onPressed: viewModel.reset,
                      icon: const Icon(Symbols.undo),
                      tooltip: locales.backupResetPath,
                    ),
                  IconButton(
                    onPressed: () => _choose(context),
                    icon: const Icon(Symbols.folder_open),
                    tooltip: locales.backupLink,
                  ),
                ],
              ),
      ),
      autovalidateMode: AutovalidateMode.always,
      validator: (value) => (value ?? '').trim().isEmpty
          ? locales.backupErrorPath
          : viewModel.error?.message(locales),
      onChanged: (_) => viewModel.typed(),
    );
  }

  Widget _statusRow(AppLocalizations locales, RecordBackup backup) {
    var (text, kind) = _status(locales, backup);
    return _row(
      InlineStatus(text: text, kind: kind),
      switch (backup.fileState) {
        BackupFileState.changed => locales.backupOverwrite,
        BackupFileState.missing => locales.backupCreate,
        BackupFileState.linked =>
          backup.error == null ? null : locales.backupRetry,
      },
      viewModel.retry,
    );
  }

  /// Shows the [status] with the button of the [action] solving it at the
  /// end, like the result of a connection test.
  Widget _row(Widget status, String? action, VoidCallback onPressed) => Row(
    spacing: WkdSpace.s3,
    children: [
      Expanded(child: status),
      if (action != null && viewModel.canEdit)
        FilledButton.tonal(
          onPressed: viewModel.busy ? null : onPressed,
          child: Text(action),
        ),
    ],
  );

  static (String, InlineStatusKind) _status(
    AppLocalizations locales,
    RecordBackup backup,
  ) {
    String date(DateTime value) =>
        DateFormat.yMd(locales.localeName).add_Hm().format(value.toLocal());
    if (backup.fileState != BackupFileState.linked) {
      return (
        backup.fileState == BackupFileState.changed
            ? locales.backupFileChanged
            : locales.backupFileMissing,
        InlineStatusKind.error,
      );
    }

    if (backup.error case var error?) {
      return (
        locales.backupRetryAt(
          backupErrorMessage(locales, error),
          date(backup.nextAttemptAt!),
        ),
        backup.state == RecordBackupState.problem
            ? InlineStatusKind.error
            : InlineStatusKind.warning,
      );
    }

    return backup.state == RecordBackupState.saved && backup.writtenAt != null
        ? (
            locales.backupSavedAt(date(backup.writtenAt!)),
            InlineStatusKind.success,
          )
        : (locales.backupWaitingInfo, InlineStatusKind.info);
  }
}
