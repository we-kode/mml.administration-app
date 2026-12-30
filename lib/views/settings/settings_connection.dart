import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/clients/connection_qr_code.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/common/zoomable_image.dart';
import 'package:mml_admin/view_models/settings/settings_connection.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// QR code with the connection settings for registering devices, shown in a
/// side sheet.
class SettingsConnectionScreen extends StatelessWidget {
  /// Initializes the instance.
  const SettingsConnectionScreen({super.key});

  /// Builds the QR code.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SettingsConnectionViewModel>(
      create: (context) => SettingsConnectionViewModel(),
      builder: (context, _) {
        var vm = Provider.of<SettingsConnectionViewModel>(
          context,
          listen: false,
        );
        var locales = AppLocalizations.of(context)!;

        return FormPane(
          title: locales.actualConnectionSettings,
          readOnly: true,
          onClose: () => Navigator.pop(context, false),
          child: AsyncContent<bool>(
            load: () => vm.init(),
            builder: (context, result) {
              return result
                  ? Center(
                      child: SizedBox.square(
                        dimension: WkdSpace.s4 * 16,
                        child: ZoomableImage(
                          image: ConnectionQrCode(
                            data: vm.connectionSettings.toString(),
                          ),
                          label: locales.enlargeQrCode,
                        ),
                      ),
                    )
                  : Container();
            },
          ),
        );
      },
    );
  }
}
