import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/selected_row.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Small chip of a tag of a list row, e.g. a group, with the [text], which
/// is marked with a check, if [active], and otherwise with the [icon] of the
/// tag or a plus. Chips, which can be clicked with [onTap], and active chips
/// on a marked row, see [SelectedRow], have an outline.
class TagChip extends StatelessWidget {
  /// Name of the tag.
  final String text;

  /// Icon of the tag.
  final IconData? icon;

  /// Whether the tag is assigned.
  final bool active;

  /// Assigns or removes the tag; null shows the chip read-only.
  final VoidCallback? onTap;

  /// Initializes the chip.
  const TagChip({
    super.key,
    required this.text,
    required this.active,
    this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: active
          ? colors.secondaryContainer
          : onTap == null
          ? colors.surfaceContainerHigh
          : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(
          Radius.circular(WkdShape.extraSmall),
        ),
        // An active chip has the color of a marked row, so it is outlined
        // there.
        side: active && SelectedRow.of(context)
            ? BorderSide(color: colors.onSecondaryContainer)
            : onTap == null
            ? BorderSide.none
            : BorderSide(color: colors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(maxWidth: WkdSpace.s4 * 10),
          padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: WkdSpace.s1,
            children: [
              Icon(
                active ? Symbols.check : icon ?? Symbols.add,
                size: WkdSpace.s3,
                color: active
                    ? colors.onSecondaryContainer
                    : colors.onSurfaceVariant,
              ),
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: active
                        ? colors.onSecondaryContainer
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
