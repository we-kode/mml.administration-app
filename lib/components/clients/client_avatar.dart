import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/clients/client_status.dart';
import 'package:mml_admin/theme/wkd_status_colors.dart';
import 'package:mml_admin/services/clients/client_status.dart';

/// Device icon of a client, which is shown in the success color of the design
/// system, while the client is online.
class ClientAvatar extends StatelessWidget {
  /// Id of the client.
  final String clientId;

  /// Icon of the device.
  final IconData icon;

  /// Initializes the avatar.
  const ClientAvatar({super.key, required this.clientId, required this.icon});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return ValueListenableBuilder<ClientStatus?>(
      valueListenable: ClientStatusService.getInstance().of(clientId),
      builder: (context, status, _) => status?.isOnline == true
          ? Icon(
              icon,
              color:
                  theme.extension<WkdStatusColors>()?.success ??
                  theme.colorScheme.primary,
            )
          : Icon(icon),
    );
  }
}
