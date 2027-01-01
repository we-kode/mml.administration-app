import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/livestreams/listening_indicator.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/clients/client_status.dart';
import 'package:mml_admin/services/clients/client_status.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Subtitle of a client, which shows live whether it is listening or online.
/// Offline clients show the [offlineText], e.g. their last activity.
class ClientStatusLine extends StatelessWidget {
  /// Id of the client.
  final String clientId;

  /// Text shown, while the client is offline.
  final String offlineText;

  /// Initializes the line.
  const ClientStatusLine({
    super.key,
    required this.clientId,
    required this.offlineText,
  });

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var style = DefaultTextStyle.of(context).style;
    return ValueListenableBuilder<ClientStatus?>(
      valueListenable: ClientStatusService.getInstance().of(clientId),
      builder: (context, status, _) {
        if (status?.isOnline != true) {
          return Text(offlineText, maxLines: 1, overflow: TextOverflow.fade);
        }

        var color =
            style.color ?? Theme.of(context).colorScheme.onSurfaceVariant;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            status!.isListening
                ? ListeningIndicator(color: color)
                : Icon(Symbols.wifi_tethering, size: WkdSpace.s4, color: color),
            const SizedBox(width: WkdSpace.s2),
            Text(
              status.isListening
                  ? locales.clientListening
                  : locales.clientOnline,
            ),
          ],
        );
      },
    );
  }
}
