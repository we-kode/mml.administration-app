import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Button of the selection bar, which deletes the selected items. It is
/// disabled and names the reason, while at least one of them is [undeletable].
class DeleteSelectedButton extends StatelessWidget {
  /// The reasons of the selected items, which cannot be deleted.
  final List<String> undeletable;

  /// Deletes the items, null disables the button.
  final VoidCallback? onPressed;

  /// Initializes the button.
  const DeleteSelectedButton({
    super.key,
    required this.undeletable,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return IconButton(
      onPressed: undeletable.isEmpty ? onPressed : null,
      icon: const Icon(Symbols.delete),
      tooltip: switch (undeletable) {
        [] => locales.remove,
        [var reason] => reason,
        _ => locales.selectedStillUsed(undeletable.length),
      },
    );
  }
}
