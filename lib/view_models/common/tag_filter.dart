import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/common/tag_filter.dart';

/// View model of the tags, which change the filter of a list.
class TagFilterViewModel<T extends TagFilter> extends ChangeNotifier {
  /// The active filter.
  final T tagFilter;

  /// Initializes the view model.
  TagFilterViewModel(this.tagFilter);

  /// Clears the filter value of the [identifier].
  Future<void> clear(String identifier) async {
    tagFilter.clear(identifier);
    notifyListeners();
  }

  /// Clears all filters, which narrow the shown entries.
  void clearFilters() {
    tagFilter.clearFilters();
    notifyListeners();
  }

  /// Updates the tag filter [identifier] with the [selectedValues]. Entries
  /// matching none of the values are loaded, if [inverted] is set.
  Future<void> updateFilter(
    String identifier,
    dynamic selectedValues, {
    bool inverted = false,
  }) async {
    tagFilter.setInverted(identifier, inverted);
    tagFilter[identifier] = selectedValues;
    notifyListeners();
  }
}
