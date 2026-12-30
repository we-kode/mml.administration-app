import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/common/subfilter.dart';

/// Subfilter with several tags, whose values are read and changed by the
/// identifier of the tag. Values are lists or flags.
abstract class TagFilter extends Subfilter {
  /// Identifiers of the filters, which return the entries matching none of
  /// their selected values.
  List<String> inverted = [];

  /// Identifiers of the filters, which narrow the shown entries.
  @protected
  List<String> get valueFilters;

  /// Whether the selected values of the filter [identifier] can be excluded.
  @protected
  bool isInvertible(String identifier);

  /// Sets the [value] of the filter [identifier] without notifying listeners.
  @protected
  void setValue(String identifier, dynamic value);

  /// Returns the value of the filter [identifier].
  dynamic operator [](String identifier);

  /// Assigns the new [value] to the filter [identifier].
  void operator []=(String identifier, dynamic value) {
    setValue(identifier, value);
    notifyListeners();
  }

  /// Whether the filter [identifier] returns the entries matching none of its
  /// selected values.
  bool isInverted(String identifier) => inverted.contains(identifier);

  /// Sets whether the filter [identifier] returns the entries matching none of
  /// its selected values. Listeners are not notified.
  void setInverted(String identifier, bool value) {
    inverted.remove(identifier);
    if (value && isInvertible(identifier)) {
      inverted.add(identifier);
    }
  }

  /// Whether the filter [identifier] is set.
  bool isNotEmpty(String identifier) => switch (this[identifier]) {
    List values => values.isNotEmpty,
    bool value => value,
    var value => value != null,
  };

  /// Whether any filter narrows the shown entries.
  bool get hasFilters => valueFilters.any(isNotEmpty);

  /// Clears the value of the filter [identifier].
  void clear(String identifier) {
    _reset(identifier);
    notifyListeners();
  }

  /// Clears all filters, which narrow the shown entries. Listeners are
  /// notified once.
  void clearFilters() {
    valueFilters.forEach(_reset);
    notifyListeners();
  }

  void _reset(String identifier) {
    setInverted(identifier, false);
    switch (this[identifier]) {
      case List values:
        values.clear();
      case bool _:
        setValue(identifier, false);
      default:
        setValue(identifier, null);
    }
  }
}
