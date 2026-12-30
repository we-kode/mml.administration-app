import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/common/model_base.dart';

/// Saves changed tags of the items of a list. The changed tags are shown at
/// once; the saves of one item run one after another, so they do not overtake
/// each other.
class ItemTagSaves {
  final VoidCallback _onChanged;
  final Map<dynamic, List<ModelBase>> _unsaved = {};
  final Map<dynamic, Future<void>> _saves = {};

  /// Initializes the saves, which call [_onChanged], when the shown tags
  /// change.
  ItemTagSaves(this._onChanged);

  /// Returns the tags shown for the [item] or null, if it has none.
  List<ModelBase>? tagsOf(ModelBase item) =>
      _unsaved[item.getIdentifier()] ?? item.getTags();

  /// Shows the changed [tags] of the [item] and runs [save] after the earlier
  /// changes of the item.
  void change(
    ModelBase item,
    List<ModelBase> tags,
    Future<void> Function() save,
  ) {
    final id = item.getIdentifier();
    _unsaved[id] = tags;
    _onChanged();
    late final Future<void> last;
    last = (_saves[id] ?? Future<void>.value())
        .then((_) => save())
        // The api service shows the error.
        .catchError((_) {})
        .whenComplete(() {
          if (_saves[id] == last) {
            _saves.remove(id);
            _unsaved.remove(id);
            _onChanged();
          }
        });
    _saves[id] = last;
  }
}
