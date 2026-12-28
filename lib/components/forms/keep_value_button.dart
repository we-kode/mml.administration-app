import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Button at the end of a field, which keeps its value for all following
/// files of a tagging session.
class KeepValueButton extends StatelessWidget {
  /// Whether the value is kept.
  final bool kept;

  /// Switches keeping the value.
  final VoidCallback onPressed;

  /// Initializes the button.
  const KeepValueButton({
    super.key,
    required this.kept,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var colors = Theme.of(context).colorScheme;
    // Smaller than the field, so the selected button stays within its border.
    return Padding(
      padding: const EdgeInsets.all(WkdSpace.s1),
      child: IconButton(
        onPressed: onPressed,
        iconSize: WkdSize.iconSmall,
        padding: EdgeInsets.zero,
        isSelected: kept,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(WkdSpace.s8),
          minimumSize: const Size.square(WkdSpace.s8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: kept ? colors.onSecondaryContainer : null,
          backgroundColor: kept ? colors.secondaryContainer : null,
        ),
        icon: const Icon(Symbols.keep),
        selectedIcon: const Icon(Symbols.keep, fill: 1),
        tooltip: kept ? locales.taggingKept : locales.taggingKeep,
      ),
    );
  }
}
