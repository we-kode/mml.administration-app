import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:mml_admin/views/settings/categories/settings_backup.dart';
import 'package:mml_admin/views/settings/categories/settings_entry.dart';
import 'package:mml_admin/views/settings/settings_compression.dart';
import 'package:mml_admin/views/settings/settings_genre_bitrate.dart';
import 'package:mml_admin/views/settings/settings_upload_validation.dart';

/// Compression, validation and backup of uploaded records.
class SettingsUpload extends StatelessWidget {
  /// View model of the settings.
  final SettingsViewModel vm;

  /// Initializes the settings.
  const SettingsUpload({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vm.canChangeCompression)
          SettingsEntry(
            icon: Symbols.data_thresholding,
            title: '${locales.defaults} ${locales.bitrate}',
            info: locales.defaultBitrateInfo,
            form: const SettingsCompressionScreen(),
            filledIcon: true,
          ),
        if (vm.canChangeCompression)
          SettingsEntry(
            icon: Symbols.data_thresholding,
            title: '${locales.genre} ${locales.bitrates}',
            info: locales.genreBitratesInfo,
            form: const SettingsGenreBitrate(),
          ),
        if (vm.canChangeUploadValidation)
          SettingsEntry(
            icon: Symbols.rule,
            title: locales.uploadValidation,
            info: locales.uploadValidationInfo,
            form: const SettingsUploadValidationScreen(),
          ),
        if (vm.backup case var backup?) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s4),
            child: FormSectionTitle(locales.backup),
          ),
          SettingsBackup(vm: vm.backupSettings, status: backup),
        ],
      ],
    );
  }
}
