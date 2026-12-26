import 'package:material_ui/material_ui.dart';

/// Row of a selection list: a checkbox before the [label], which is checked,
/// if the item is [selected]. A [partly] selected item, e.g. a group of only
/// some of the chosen records, has a muted check.
class SelectionRow extends StatelessWidget {
  /// Name of the item.
  final String label;

  /// Whether the item is selected.
  final bool selected;

  /// Whether the item is selected for some of the chosen items only.
  final bool partly;

  /// Selects or deselects the item; null shows the row read-only.
  final VoidCallback? onToggle;

  /// Initializes the row.
  const SelectionRow({
    super.key,
    required this.label,
    required this.selected,
    this.partly = false,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: partly && !selected
          ? Theme.of(context).colorScheme.onSurfaceVariant
          : null,
      title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      value: selected || partly,
      onChanged: onToggle == null ? null : (_) => onToggle!(),
    );
  }
}
