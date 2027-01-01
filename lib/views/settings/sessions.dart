import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/settings/sessions.dart';
import 'package:provider/provider.dart';

/// Side sheet that lists the active login sessions of the admin and ends them.
class SessionsScreen extends StatelessWidget {
  /// Initializes the instance.
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SessionsViewModel>(
      create: (context) => SessionsViewModel(),
      builder: (context, _) {
        var vm = Provider.of<SessionsViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;
        var format = DateFormat.yMd().add_Hm();
        String date(DateTime? value) =>
            value == null ? '-' : format.format(value.toLocal());

        return FormPane(
          title: locales.sessions,
          readOnly: true,
          onClose: () => Navigator.pop(context),
          actions: [
            TextButton.icon(
              onPressed: () => vm.logoutAllDevices(context),
              icon: const Icon(Symbols.logout),
              label: Text(locales.logoutAllDevices),
            ),
          ],
          child: AsyncContent(
            load: () => vm.init(),
            builder: (context, result) {
              return Consumer<SessionsViewModel>(
                builder: (context, vm, _) {
                  return Column(
                    children: ListTile.divideTiles(
                      context: context,
                      tiles: [
                        for (var session in vm.sessions)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              session.isCurrent
                                  ? Symbols.computer
                                  : Symbols.devices,
                            ),
                            title: Row(
                              children: [
                                Flexible(
                                  child: Tooltip(
                                    message:
                                        session.deviceInfo ??
                                        locales.sessionUnknownDevice,
                                    child: Text(
                                      session.deviceInfo ??
                                          locales.sessionUnknownDevice,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                                if (session.isCurrent)
                                  Text(' · ${locales.sessionThisDevice}'),
                              ],
                            ),
                            subtitle: Text(
                              '${locales.sessionSignedInAt(date(session.createdAt))}\n'
                              '${locales.sessionLastActivity(date(session.lastActivity))}',
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              icon: const Icon(Symbols.logout),
                              tooltip: locales.sessionEnd,
                              onPressed: () => vm.end(context, session),
                            ),
                          ),
                      ],
                    ).toList(),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
