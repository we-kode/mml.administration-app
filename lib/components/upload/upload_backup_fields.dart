import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/upload/upload_backup.dart';

/// Switch for the backup of the raw files of a session with the fields of the session, if
/// the names of the backup contain them.
class UploadBackupFields extends StatelessWidget {
  /// View model of the fields, which must be loaded.
  final UploadBackupViewModel viewModel;

  /// Initializes the fields.
  const UploadBackupFields({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: WkdSpace.s3,
        children: [
          WkdSwitchTile(
            contentPadding: EdgeInsets.zero,
            title: Text(locales.backupUpload),
            subtitle: Text(locales.backupUploadInfo),
            value: viewModel.enabled,
            onChanged: viewModel.toggle,
          ),
          if (viewModel.needsSession)
            TextFormField(
              initialValue: viewModel.session?.toString(),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(_maxDigits),
              ],
              decoration: InputDecoration(
                labelText: locales.backupSession.required,
              ),
              autovalidateMode: AutovalidateMode.always,
              validator: (value) => (int.tryParse(value ?? '') ?? 0) < 1
                  ? locales.taggingTrackMissing
                  : null,
              onChanged: (value) => viewModel.session = int.tryParse(value),
            ),
          if (viewModel.needsSessionName)
            TextFormField(
              initialValue: viewModel.sessionName,
              decoration: InputDecoration(labelText: locales.backupSessionName),
              onChanged: (value) => viewModel.sessionName = value,
            ),
        ],
      ),
    );
  }
}

/// Largest number of digits of a session.
const int _maxDigits = 4;
