import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Content of the disabled delete action of a context menu with the [reason]
/// why the item cannot be deleted.
class UndeletableHint extends StatelessWidget {
  /// Why the item cannot be deleted.
  final String reason;

  /// Initializes the hint.
  const UndeletableHint({super.key, required this.reason});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var color = theme.disabledColor;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: WkdSize.dropdown * 1.5),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: WkdSpace.s2),
        child: Row(
          spacing: WkdSpace.s3,
          children: [
            Icon(Symbols.delete, color: color),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context)!.remove),
                  Text(
                    reason,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
