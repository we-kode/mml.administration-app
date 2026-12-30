import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/cover_image.dart';
import 'package:mml_admin/extensions/library/library_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Tile of a cover in a grid with its image, name and usage. The [selected]
/// or opened cover is highlighted.
class CoverTile extends StatelessWidget {
  /// The shown cover.
  final Cover cover;

  /// Whether the cover is selected or its form is open.
  final bool selected;

  /// Whether the tile shows a checkbox.
  final bool selecting;

  /// Called on a click.
  final VoidCallback onTap;

  /// Called with the global position on a secondary click.
  final ValueChanged<Offset>? onContextMenu;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Initializes the tile.
  const CoverTile({
    super.key,
    required this.cover,
    required this.onTap,
    this.selected = false,
    this.selecting = false,
    this.onContextMenu,
    this.onLongPress,
  });

  /// Height of the texts below the image.
  static double textHeight(BuildContext context) {
    var texts = Theme.of(context).textTheme;
    var scaler = MediaQuery.textScalerOf(context);
    double line(TextStyle style) =>
        scaler.scale(style.fontSize!) * (style.height ?? 1.5);
    return line(texts.bodyMedium!) + line(texts.bodySmall!) + WkdSpace.s2 * 2;
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    var colors = theme.colorScheme;
    var name = locales.coverName(cover);
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? colors.secondaryContainer : colors.surfaceContainer,
        borderRadius: BorderRadius.circular(WkdShape.medium),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          onSecondaryTapUp: onContextMenu == null
              ? null
              : (details) => onContextMenu!(details.globalPosition),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) => CoverImage(
                        cover.fileName,
                        fit: BoxFit.cover,
                        width: constraints.maxWidth,
                      ),
                    ),
                    if (selecting)
                      Positioned(
                        left: WkdSpace.s2,
                        top: WkdSpace.s2,
                        child: _checkbox(context),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(WkdSpace.s2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Tooltip(
                        message: name,
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: selected
                                ? colors.onSecondaryContainer
                                : colors.onSurface,
                          ),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          locales.coverUsage(cover),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: selected
                                ? colors.onSecondaryContainer
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _checkbox(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(WkdShape.extraSmall),
      ),
      child: Icon(
        selected ? Symbols.check_box : Symbols.check_box_outline_blank,
        color: selected ? colors.primary : colors.onSurfaceVariant,
      ),
    );
  }
}
