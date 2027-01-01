import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Line of a client, which waits for the approval of an admin.
class PendingClientLine extends StatelessWidget {
  /// Initializes the line.
  const PendingClientLine({super.key});

  @override
  Widget build(BuildContext context) {
    final color =
        DefaultTextStyle.of(context).style.color ??
        Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Symbols.hourglass_top, size: WkdSpace.s4, color: color),
        const SizedBox(width: WkdSpace.s2),
        Flexible(
          child: Text(
            AppLocalizations.of(context)!.clientPending,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
