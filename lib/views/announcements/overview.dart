import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/announcements/announcement.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/view_models/announcements/overview.dart';
import 'package:mml_admin/views/announcements/edit.dart';
import 'package:provider/provider.dart';

/// Overview screen of the announcements shown to the clients.
class AnnouncementsScreen extends StatelessWidget {
  /// Initializes the instance.
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AnnouncementsViewModel>(
      create: (context) => AnnouncementsViewModel(),
      builder: (context, _) {
        var vm = Provider.of<AnnouncementsViewModel>(context, listen: false);

        return AsyncContent<bool>(
          load: () => vm.init(),
          builder: (context, result) {
            if (!vm.isSupported) {
              return Center(
                child: Text(
                  AppLocalizations.of(context)!.announcementsNotSupported,
                ),
              );
            }

            return AsyncListView(
              deleteItems: vm.canDelete
                  ? <T>(List<T> items) => vm.delete(context, items)
                  : null,
              showAddButton: vm.canCreate,
              addItem: () async =>
                  await showSideSheet<bool>(
                    context: context,
                    builder: (context) =>
                        const AnnouncementEditDialog(id: null),
                  ) ??
                  false,
              editItem: !vm.canEdit
                  ? null
                  : (ModelBase item, Subfilter? subfilter) async =>
                        await showSideSheet<bool>(
                          context: context,
                          reopen: true,
                          builder: (context) => AnnouncementEditDialog(
                            id: (item as Announcement).notificationId,
                          ),
                        ) ??
                        false,
              loadData: vm.load,
              availableTags: vm.groups,
              onChangedAvailableTags: vm.groupsChanged,
              enableFastActionSwitch: vm.canAssignGroups,
            );
          },
        );
      },
    );
  }
}
