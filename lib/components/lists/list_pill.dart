import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/selected_row.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Small label at the end of a list row, e.g. a state, with the text style
/// of the duration of records and the corners of the chips. Without a
/// [color] it is outlined, and so is a filled pill on a marked row, see
/// [SelectedRow], whose color it may share.
class ListPill extends StatelessWidget {
  /// The text.
  final String text;

  /// Icon before the text.
  final Widget? icon;

  /// Fill of the pill or null for an outline.
  final Color? color;

  /// Color of the text.
  final Color? textColor;

  /// Whether the text is emphasized.
  final bool strong;

  /// Initializes the pill.
  const ListPill({
    super.key,
    required this.text,
    this.icon,
    this.color,
    this.textColor,
    this.strong = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WkdSpace.s2,
        vertical: WkdSpace.s1 / 2,
      ),
      decoration: BoxDecoration(
        color: color,
        border: color == null
            ? Border.all(color: colors.outlineVariant)
            : SelectedRow.of(context)
            ? Border.all(color: colors.onSecondaryContainer)
            : null,
        borderRadius: BorderRadius.circular(WkdShape.extraSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: WkdSpace.s1,
        children: [
          ?icon,
          Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: textColor ?? colors.onSurfaceVariant,
              fontWeight: strong ? FontWeight.w500 : null,
            ),
          ),
        ],
      ),
    );
  }
}
