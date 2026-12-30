import 'package:material_ui/material_ui.dart';

/// Closes the form of the [context] with true, if [save] succeeded.
Future<void> saveAndClose(
  BuildContext context,
  Future<bool> Function() save,
) async {
  var nav = Navigator.of(context);
  if (await save()) {
    nav.pop(true);
  }
}
