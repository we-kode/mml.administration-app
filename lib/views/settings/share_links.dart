import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/settings/share_links.dart';
import 'package:provider/provider.dart';

/// Side sheet that lists the active share links of the admin and deletes them.
class ShareLinksScreen extends StatelessWidget {
  /// Initializes the instance.
  const ShareLinksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ShareLinksViewModel>(
      create: (context) => ShareLinksViewModel(),
      builder: (context, _) {
        var vm = Provider.of<ShareLinksViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;
        var format = DateFormat.yMd().add_Hm();

        return FormPane(
          title: locales.shareMyLinks,
          readOnly: true,
          onClose: () => Navigator.pop(context),
          child: AsyncContent(
            load: () => vm.init(),
            builder: (context, result) {
              return Consumer<ShareLinksViewModel>(
                builder: (context, vm, _) {
                  if (vm.links.isEmpty) {
                    return Text(locales.shareNoLinks);
                  }

                  return Column(
                    children: ListTile.divideTiles(
                      context: context,
                      tiles: [
                        for (var link in vm.links)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              '${locales.shareLinkRecords(link.recordCount)}'
                              '${link.singleUse ? ' · ${locales.shareSingleUse}' : ''}'
                              '${link.allowListening ? ' · ${locales.shareListening}' : ''}',
                            ),
                            subtitle: Text(
                              '${locales.shareLinkCreatedAt(format.format(link.createdAt.toLocal()))}\n'
                              '${locales.invitationExpiresAt(format.format(link.expiresAt.toLocal()))}',
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              icon: const Icon(Symbols.delete),
                              tooltip: locales.remove,
                              onPressed: () => vm.delete(context, link),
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
