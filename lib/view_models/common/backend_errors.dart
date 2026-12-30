import 'dart:io';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/extensions/common/dio_exception.dart';

/// Errors of the fields of a form, which the server rejected, and the saving
/// of the form, which all edit forms share.
mixin BackendErrors {
  /// Errors of the server by the name of the field.
  Map<String, List<String>> errors = {};

  /// Returns the [error] of the field with the [fieldName] found by the app,
  /// followed by the errors of the server for it, one per line.
  String? withBackendErrors(String fieldName, String? error) {
    var server = errors[fieldName];
    if (server == null || server.isEmpty) {
      return error;
    }

    return [?error, ...server].join('\n');
  }

  /// Removes the errors of the server for the field with the [fieldName],
  /// e.g. when it was changed.
  void clearBackendErrors(String fieldName) {
    errors.remove(fieldName);
  }

  /// Fills the form opened in the [context] with [load] and returns whether
  /// it succeeded. Otherwise the form is closed; an object, which does not
  /// exist anymore, is shown. Listeners are notified after the build of the
  /// form at the earliest.
  Future<bool> loadForm(
    BuildContext context,
    Future<void> Function() load,
  ) async {
    await Future<void>.microtask(() {});
    try {
      await load();
      return true;
    } catch (e) {
      if (e is DioException && e.isNotFound) {
        var messenger = MessengerService.getInstance();
        messenger.showMessage(messenger.notFound);
      }

      if (context.mounted) Navigator.pop(context, true);
      return false;
    }
  }

  /// Saves the form of the [formKey] with [save], if its fields are valid,
  /// and returns whether the form is done: it was saved, or its object does
  /// not exist anymore, which is shown. Errors of the fields, which the
  /// server rejected, are shown in the fields. Other errors of the server are
  /// passed to [onError].
  Future<bool> saveForm(
    GlobalKey<FormState> formKey,
    Future<void> Function() save, {
    void Function(DioException error)? onError,
  }) async {
    var form = formKey.currentState!;
    if (!form.validate()) {
      return false;
    }

    form.save();
    try {
      await save();
      return true;
    } on DioException catch (e) {
      var response = e.response;
      if (response?.statusCode == HttpStatus.notFound) {
        var messenger = MessengerService.getInstance();
        messenger.showMessage(messenger.notFound);
        return true;
      }

      var data = response?.data;
      if (response?.statusCode == HttpStatus.badRequest &&
          data is Map &&
          data['errors'] is Map) {
        errors = (data['errors'] as Map).map(
          (key, value) => MapEntry(key.toString(), List<String>.from(value)),
        );
        formKey.currentState?.validate();
        return false;
      }

      onError?.call(e);
      return false;
    }
  }
}
