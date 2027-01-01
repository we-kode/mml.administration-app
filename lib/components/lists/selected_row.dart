import 'package:material_ui/material_ui.dart';

/// Tells the widgets of a list row, whether the row is marked with the
/// secondary container, so filled labels in its color stay visible.
class SelectedRow extends InheritedWidget {
  /// Whether the row is marked.
  final bool selected;

  /// Initializes the scope of the row [child].
  const SelectedRow({super.key, required this.selected, required super.child});

  /// Returns whether the row around the [context] is marked.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SelectedRow>()?.selected ??
      false;

  @override
  bool updateShouldNotify(SelectedRow oldWidget) =>
      selected != oldWidget.selected;
}
