import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/key_hint.dart';
import 'package:mml_admin/components/common/profile_button.dart';
import 'package:mml_admin/components/dialogs/app_update_dialog.dart';
import 'package:mml_admin/components/filter/wkd_search_bar.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/upload/upload_indicator.dart';
import 'package:mml_admin/models/common/shortcut_keys.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/settings/app_update_status.dart';
import 'package:mml_admin/view_models/main/main.dart';
import 'package:mml_admin/view_models/main/page_header.dart';
import 'package:mml_admin/view_models/settings/app_update.dart';
import 'package:mml_admin/view_models/upload/upload.dart';
import 'package:mml_admin/views/main/page_title.dart';
import 'package:mml_admin/views/settings/sessions.dart';
import 'package:provider/provider.dart';

/// Header of the shown page with its title, the number of its entries, its search
/// and actions, the uploads and the profile menu.
class MainHeader extends StatelessWidget {
  /// View model of the main view.
  final MainViewModel vm;

  /// Initializes the widget.
  const MainHeader({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var update = context.watch<AppUpdateViewModel>();
    var updateShown = switch (update.status) {
      AppUpdateStatus.available ||
      AppUpdateStatus.downloading ||
      AppUpdateStatus.downloadFailed => true,
      _ => false,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        WkdSpace.s6,
        WkdSpace.s2,
        WkdSpace.s3,
        WkdSpace.s2,
      ),
      child: Consumer<PageHeaderViewModel>(
        builder: (context, header, _) => Row(
          spacing: WkdSpace.s2,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _titleWidth),
              child:
                  header.heading ??
                  PageTitle(vm: vm, title: header.title, count: header.count),
            ),
            const SizedBox(width: WkdSpace.s4),
            Expanded(
              child:
                  header.content ??
                  (header.search == null
                      ? const SizedBox.shrink()
                      : WkdSearchBar(
                          controller: header.search,
                          focusNode: header.searchFocus,
                          onChanged: header.onSearch,
                          shortcut: KeyHint(
                            '${ShortcutKeys.primary(vm.locales)} F',
                          ),
                        )),
            ),
            ...header.actions,
            UploadIndicator(onOpen: _openQueue()),
            ListenableBuilder(
              listenable: vm.appearanceChanges,
              builder: (context, _) => ProfileButton(
                name: vm.userName,
                server: vm.serverName,
                onSettings: vm.openSettings,
                onChangePassword: vm.canChangePassword
                    ? vm.changePassword
                    : null,
                onSessions: () => showSideSheet(
                  context: context,
                  builder: (_) => const SessionsScreen(),
                ),
                themeMode: vm.themeMode,
                onThemeMode: vm.setThemeMode,
                update: updateShown
                    ? update.latestVersion ?? update.currentVersion
                    : null,
                onUpdate: () => AppUpdateDialog.show(context, update),
                onLogout: vm.logout,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Returns the action, which shows the queue of the uploads instead of the
  /// tagging session, or null, if the admin cannot open it.
  Future<bool> Function()? _openQueue() {
    final open = vm.openUpload;
    if (open == null) {
      return null;
    }

    return () async {
      if (!(await vm.confirmLeave?.call() ?? true) || !await open()) {
        return false;
      }

      UploadViewModel.showsTagging.value = false;
      return true;
    };
  }
}

/// Largest width of the page title (20rem).
const double _titleWidth = WkdSpace.s4 * 20;
