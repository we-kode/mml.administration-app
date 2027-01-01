import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';
import 'package:mml_admin/view_models/main/side_pane.dart';

/// Forms, which the entries of the settings open next to them.
class SettingsForms extends ChangeNotifier with DisposableNotifier {
  final SidePaneController? _pane;

  /// Title of the entry, whose form is shown, or null.
  String? opened;

  /// Initializes the forms, which are shown in the [_pane].
  SettingsForms(this._pane);

  /// Shows the [form] of the entry with the [title], which is marked while
  /// its form is shown.
  Future<void> open(BuildContext context, String title, Widget form) async {
    var previous = opened;
    opened = title;
    notifyListeners();
    await showSideSheet<void>(
      context: context,
      reopen: true,
      builder: (_) => form,
    );
    if (opened == title) {
      // The previous form stays, if its changes were not discarded.
      opened = (_pane?.isOpen ?? false) ? previous : null;
      notifyListeners();
    }
  }

  /// Closes the shown form. Returns false, if the admin keeps its unsaved
  /// changes.
  Future<bool> leave(BuildContext context) async =>
      await _pane?.leave(context) ?? true;
}
