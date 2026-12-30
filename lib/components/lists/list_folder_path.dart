import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Path of the folder, which a list shows, with the button to go up.
class ListFolderPath extends StatelessWidget {
  /// The path, whose parts are separated by hyphens.
  final String path;

  /// Shows the folder above.
  final VoidCallback onUp;

  /// Initializes the path.
  const ListFolderPath({super.key, required this.path, required this.onUp});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    return Row(
      children: [
        IconButton(
          onPressed: onUp,
          icon: const Icon(Symbols.arrow_upward),
          tooltip: locales.folderUp,
        ),
        const SizedBox(width: WkdSpace.s1),
        Flexible(
          child: Text(
            path.split('-').map((part) => part.trim()).join(' › '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
        ),
      ],
    );
  }
}
