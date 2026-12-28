import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/zoomable_image.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Square cover of a form, which is enlarged by a click, with a menu of the
/// [actions] changing it.
class CoverFrame extends StatelessWidget {
  /// The shown image or null without cover.
  final Widget? image;

  /// Width and height of the cover.
  final double size;

  /// Icons, names and callbacks of the menu, which is hidden without them.
  final List<(IconData, String, VoidCallback)> actions;

  /// Initializes the cover.
  const CoverFrame({
    super.key,
    required this.image,
    required this.size,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(WkdShape.medium),
      child: Container(
        height: size,
        width: size,
        color: colors.surfaceContainerHighest,
        child: Stack(
          fit: StackFit.expand,
          children: [
            image == null
                ? const Icon(Symbols.music_note)
                : ZoomableImage(image: image!),
            if (actions.isNotEmpty)
              Positioned(
                right: WkdSpace.s1,
                bottom: WkdSpace.s1,
                child: MenuAnchor(
                  menuChildren: [
                    for (var (icon, label, onPressed) in actions)
                      MenuItemButton(
                        leadingIcon: Icon(icon),
                        onPressed: onPressed,
                        child: Text(label),
                      ),
                  ],
                  builder: (context, controller, _) => ActionChip(
                    backgroundColor: colors.secondaryContainer,
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      '${AppLocalizations.of(context)!.cover} ▾',
                      style: TextStyle(color: colors.onSecondaryContainer),
                    ),
                    onPressed: () => controller.isOpen
                        ? controller.close()
                        : controller.open(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
