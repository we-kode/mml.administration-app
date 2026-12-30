import 'package:mml_admin/models/common/subfilter.dart';

/// Filter of the raw files of a tagging session, which are not processed yet.
class OpenFilesFilter extends Subfilter {
  bool _active = true;

  /// Whether only the open files are shown.
  bool get active => _active;

  set active(bool value) {
    _active = value;
    notifyListeners();
  }
}
