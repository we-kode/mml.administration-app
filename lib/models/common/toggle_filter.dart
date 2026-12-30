import 'package:mml_admin/models/common/subfilter.dart';

/// Filter, which is either on or off.
class ToggleFilter extends Subfilter {
  bool _active;

  /// Initializes the filter.
  ToggleFilter({bool active = false}) : _active = active;

  /// Whether the filter is on.
  bool get active => _active;

  set active(bool value) {
    _active = value;
    notifyListeners();
  }
}
