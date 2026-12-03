import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/settings/sessions.dart';
import 'package:provider/provider.dart';

/// Dialog that lists the active login sessions of the admin and ends them.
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

        return AlertDialog(
          title: Text(locales.sessions),
          content: SizedBox(
            width: 480,
            child: FutureBuilder(
              future: vm.init(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [CircularProgressIndicator()],
                  );
                }

                return Consumer<SessionsViewModel>(
                  builder: (context, vm, _) {
                    return ListView(
                      shrinkWrap: true,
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
          ),
          actions: [
            TextButton.icon(
              onPressed: () => vm.logoutAllDevices(context),
              icon: const Icon(Symbols.logout),
              label: Text(locales.logoutAllDevices),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(locales.close),
            ),
          ],
        );
      },
    );
  }
}
