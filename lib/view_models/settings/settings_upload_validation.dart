import 'dart:io';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/components/forms/tag_field.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/records/record.dart';
import 'package:mml_admin/services/settings/record_settings.dart';
import 'package:mml_admin/types/records/record_validation_state.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

class SettingsUploadValidationViewModel extends ChangeNotifier
    with DisposableNotifier {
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
  final RecordSettingsService _recordService =
      RecordSettingsService.getInstance();

  /// Initialize the registration client view model.
  Future<bool> init(BuildContext context) async {
    return Future<bool>.microtask(() async {
      _context = context;
      if (!_context.mounted) {
        return false;
      }
      locales = AppLocalizations.of(_context)!;
      model = await _recordService.getValidationSettings();
      return true;
    });
  }

  /// Returns the known albums, whose names contain the [text].
  Future<ModelList> getAlbums(String text) =>
      RecordService.getInstance().getAlbums(text, 0, suggestionsTake);

  /// Returns the known genres, whose names contain the [text].
  Future<ModelList> getGenres(String text) =>
      RecordService.getInstance().getGenres(text, 0, suggestionsTake);

  /// Returns the error of the [format] of file names or null, if it is a
  /// valid regular expression.
  String? validateFileName(String? format) {
    try {
      RegExp(format ?? '');
      return null;
    } on FormatException {
      return locales.invalidFilenameFormat;
    }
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
  Future<void> save() async {
    var nav = Navigator.of(_context);

    var shouldClose = false;

    try {
      await _recordService.saveValidationSettings(model);
      shouldClose = true;
    } on DioException catch (e) {
      // Other errors are handled by the api service.
      if (e.response?.statusCode == HttpStatus.badRequest) {
        MessengerService.getInstance().showMessage(
          locales.invalidFilenameFormat,
        );
      }
    } catch (e) {
      // Catch all errors and do nothing, since handled by api service!
    } finally {
      if (shouldClose) {
        nav.pop(true);
      }
    }
  }

  /// Closes the view if user aborts registration view.
  Future<void> abort() async {
    var nav = Navigator.of(_context);
    nav.pop(false);
  }
}
