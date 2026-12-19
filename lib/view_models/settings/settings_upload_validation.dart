import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/progress_indicator.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/record_validation.dart';
import 'package:mml_admin/services/record.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/types/record_validation_state.dart';

class SettingsUploadValidationViewModel extends ChangeNotifier {
  final RouterService _routerService = RouterService.getInstance();

  /// Global key of the upload settings form.
  ///
  /// Is used to call validate and save on the form.
  final uploadValidationSettingsKey = GlobalKey<FormState>();

  /// Current build context.
  late BuildContext _context;

  /// Locales of the application.
  late AppLocalizations locales;

  /// The model of this view model.
  late RecordValidation model;

  /// [RecordService] used to load data of the record settings.
  final RecordService _recordService = RecordService.getInstance();

  /// Initialize the registration client view model.
  Future<bool> init(BuildContext context) async {
    return Future<bool>.microtask(() async {
      _context = context;
      if (!_context.mounted) {
        return false;
      }
      locales = AppLocalizations.of(_context)!;
      try {
        model = await _recordService.getValidationSettings();
      } catch (e) {
        // Catch all errors and do nothing, since handled by api service!
      }
      return true;
    });
  }

  /// Updates the view model state
  void update(String key, int? index) {
    switch (index) {
      case 0:
        model[key] = RecordValidationState.doNotValidate;
        break;
      case 1:
        model[key] = RecordValidationState.validate;
        break;
      case 2:
        model[key] = RecordValidationState.required;
        break;
    }
    notifyListeners();
  }

  /// returns numbered value of validation state
  int validationState(String key) {
    final state = model[key];
    switch (state) {
      case RecordValidationState.doNotValidate:
        return 0;
      case RecordValidationState.validate:
        return 1;
      case RecordValidationState.required:
        return 2;
    }
  }

  /// Updates the registered client or aborts, if the user cancels the operation.
  void save() async {
    var nav = Navigator.of(_context);

    showProgressIndicator();

    var shouldClose = false;

    try {
      await _recordService.saveValidationSettings(model);
      shouldClose = true;
    } catch (e) {
      // Catch all errors and do nothing, since handled by api service!
    } finally {
      _routerService.navigatorKey.currentState!.pop();

      if (shouldClose) {
        nav.pop(true);
      }
    }
  }

  /// Closes the view if user aborts registration view.
  void abort() async {
    var nav = Navigator.of(_context);
    showProgressIndicator();
    _routerService.navigatorKey.currentState!.pop();
    nav.pop(false);
  }
}
