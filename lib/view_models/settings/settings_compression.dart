import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/settings/settings.dart';
import 'package:mml_admin/services/settings/record_settings.dart';
import 'package:mml_admin/view_models/common/backend_errors.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

class SettingsCompressionViewModel extends ChangeNotifier with BackendErrors {
  /// [RecordService] used to load data of the record settings.
  final RecordSettingsService _recordService =
      RecordSettingsService.getInstance();

  /// Locales of the application.
  late AppLocalizations locales;

  /// Global key of the upload settings form.
  ///
  /// Is used to call validate and save on the form.
  final uploadSettingsKey = GlobalKey<FormState>();

  /// Uplaod [Settings].
  late Settings settings = Settings();

  /// Name of compression rate field in the errors response.
  final String compressionField = 'CompressionRate';

  /// Initialize the registration client view model.
  Future<bool> init(BuildContext context) async {
    return Future<bool>.microtask(() async {
      if (!context.mounted) {
        return false;
      }
      locales = AppLocalizations.of(context)!;
      try {
        settings = await _recordService.getSettings();
      } catch (e) {
        // Catch all errors and do nothing, since handled by api service!
      }
      return true;
    });
  }

  String? validateCompressionRate(String? compressionRate) {
    var compression = int.tryParse(compressionRate ?? '0');
    var error = compression == null || compression > 0
        ? null
        : locales.invalidCompressionRate;

    return withBackendErrors(compressionField, error);
  }

  /// Saves the settings and returns whether the form is done.
  Future<bool> save() =>
      saveForm(uploadSettingsKey, () => _recordService.saveSettings(settings));
}
