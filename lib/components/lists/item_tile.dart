import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/selected_row.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_state.dart';

/// Row of an [item] of a list with its avatar, texts, metadata and [tags].
class ItemTile extends StatelessWidget {
  /// The shown item.
  final ModelBase item;

  /// Tags below the texts.
  final Widget? tags;

  /// Widget shown on top of the avatar.
  final Widget? overlay;

  /// Whether the item is opened next to the list.
  final bool selected;

  /// Whether the row is chosen with the arrow keys.
  final bool focused;

  /// Whether items are being selected, so a checkbox is shown.
  final bool selecting;

  /// Whether the item is one of the selected ones.
  final bool checked;

  /// Whether only the height of the row is measured, so content of known size
  /// is left out.
  final bool isMeasured;

  /// Selects the item or removes it from the selection.
  final VoidCallback? onChecked;

  /// Shows the menu of the item at a global position. Null hides the button.
  final ValueChanged<Offset>? onMenu;

  /// Called on a click of the row.
  final VoidCallback? onTap;

  /// Called on a long press of the row.
  final VoidCallback? onLongPress;

  /// Initializes the row.
  const ItemTile({
    super.key,
    required this.item,
    this.tags,
    this.overlay,
    this.selected = false,
    this.focused = false,
    this.selecting = false,
    this.checked = false,
    this.isMeasured = false,
    this.onChecked,
    this.onMenu,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: selected
          ? theme.colorScheme.onSecondaryContainer
          : theme.colorScheme.onSurfaceVariant,
    );
    final subtitleWidget = item.getSubtitleWidget(context);
    final subtitle = item.getSubtitle(context);
    final note = item.getSubtitleNote(context);
    final hasSubtitle = subtitleWidget != null || subtitle != null;
    final metadata =
        item.getMetadataWidget(context) ??
        (item.getMetadata(context) == null
            ? null
            : Text(
                item.getMetadata(context)!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ));
    final subMetadata =
        item.getSubMetadataWidget(context) ??
        (item.getSubMetadataSpan(context) == null
            ? null
            : Text.rich(item.getSubMetadataSpan(context)!, style: muted));
    final caption = item.getDisplayDescriptionSuffix(context);
    final leadingTile = _leading(context);
    final leading = caption == null || leadingTile == null
        ? leadingTile
        // The list tile limits the height of the leading widget, so the
        // caption reaches into the space below, which the tags take.
        : SizedBox(
            width: _leadingWidth,
            height: _avatarSize,
            child: OverflowBox(
              maxHeight: double.infinity,
              alignment: Alignment.topCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: WkdSpace.s1,
                children: [
                  leadingTile,
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(caption, maxLines: 1, style: muted),
                  ),
                ],
              ),
            ),
          );

    return SelectedRow(
      selected: selected,
      child: ListTile(
        tileColor: focused
            ? theme.colorScheme.onSurface.withValues(alpha: WkdState.focus)
            : null,
        selected: selected,
        leading: leading,
        isThreeLine: hasSubtitle && tags != null,
        title: Text(
          item.getDisplayDescription(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: hasSubtitle || tags != null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ?subtitleWidget,
                  if (subtitleWidget == null && subtitle != null)
                    Text.rich(
                      TextSpan(
                        text: subtitle,
                        children: [
                          if (note != null)
                            TextSpan(
                              text: ' · $note',
                              style: const TextStyle(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ?tags,
                ],
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: WkdSpace.s3,
          children: [
            if (metadata != null || subMetadata != null)
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                // Without metadata the sub metadata keeps its place in the
                // second line, like in the other lists.
                children: [
                  metadata ?? Text(' ', style: theme.textTheme.bodyMedium),
                  ?subMetadata,
                ],
              ),
            if (onMenu != null)
              Builder(
                builder: (context) => IconButton(
                  onPressed: () {
                    var box = context.findRenderObject() as RenderBox;
                    onMenu!(
                      box.localToGlobal(box.size.bottomLeft(Offset.zero)),
                    );
                  },
                  icon: const Icon(Symbols.more_vert),
                  tooltip: AppLocalizations.of(context)!.moreActions,
                ),
              ),
          ],
        ),
        onTap: onTap,
        onLongPress: onLongPress,
      ),
    );
  }

  /// Returns the avatar or the icon of the item, with the checkbox while items
  /// are being selected.
  Widget? _leading(BuildContext context) {
    var prefix = item.getPrefixIcon(context);
    return item.getAvatar(context) == null
        ? !selecting
              // The icon is as high as an avatar, so it stays centered beside
              // title and subtitle, also above tags.
              ? prefix == null
                    ? null
                    : SizedBox(
                        height: _avatarSize,
                        child: Center(widthFactor: 1, child: prefix),
                      )
              : _checkbox()
        : Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(WkdShape.extraSmall),
                ),
                child: Container(
                  height: _avatarSize,
                  width: _avatarSize,
                  color: item.framedAvatar
                      ? Theme.of(context).colorScheme.surfaceContainerHighest
                      : null,
                  child: isMeasured ? null : item.getAvatar(context),
                ),
              ),
              if (overlay != null && !isMeasured && !selecting)
                Positioned.fill(child: overlay!),
              if (item.getSecureState(context) != null)
                Positioned(
                  top: WkdSpace.s1 / 2,
                  right: WkdSpace.s1 / 2,
                  child: item.getSecureState(context)!,
                ),
              if (selecting)
                Positioned(
                  bottom: -WkdSpace.s2,
                  right: -WkdSpace.s2,
                  child: _checkbox(),
                ),
            ],
          );
  }

  Widget _checkbox() => Checkbox(
    splashRadius: 0,
    side: BorderSide.none,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(WkdShape.extraSmall)),
    ),
    onChanged: (_) => onChecked?.call(),
    value: checked,
  );
}

/// Width of the avatar with its caption (3.5rem).
const double _leadingWidth = WkdSpace.s4 * 3.5;

/// Size of the avatar of an item (2.5rem).
const double _avatarSize = WkdSize.control;
