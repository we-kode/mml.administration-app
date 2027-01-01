import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Message in the place of a list, which has no items or [failed] to load,
/// with the button loading it again, if [onReload] is set.
class ListMessage extends StatelessWidget {
  /// Whether the list failed to load.
  final bool failed;

  /// Loads the list again.
  final VoidCallback? onReload;

  /// Text for a list without items, by default that there are no data.
  final String? text;

  /// Initializes the message.
  const ListMessage({super.key, this.failed = false, this.onReload, this.text});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(WkdSpace.s2),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: WkdSpace.s2,
          children: [
            Text(
              failed ? locales.loadFailed : text ?? locales.noData,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: failed
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (onReload != null)
              TextButton.icon(
                onPressed: onReload,
                icon: const Icon(Symbols.refresh),
                label: Text(locales.reload),
              ),
          ],
        ),
      ),
    );
  }
}
