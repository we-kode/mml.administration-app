import 'package:mml_admin/models/common/subfilter.dart';

/// Filter of the entries of the catalog, which are used nowhere.
class UnassignedFilter extends Subfilter {
  bool _active = false;

  /// Whether only unused entries are shown.
  bool get active => _active;

  set active(bool value) {
    _active = value;
    notifyListeners();
  }
}
