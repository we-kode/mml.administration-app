import 'package:mml_admin/models/common/model_base.dart';

/// Changes the items of a list, which others refer to.
extension ReplaceItems<T> on List<T> {
  /// Replaces all items by the [items].
  void replaceWith(List<ModelBase> items) => this
    ..clear()
    ..addAll(items.cast<T>());
}
