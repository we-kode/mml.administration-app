import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/save_and_close.dart';
import 'package:mml_admin/components/livestreams/livestream_listen_button.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/livestreams/livestream_preview.dart';
import 'package:mml_admin/components/livestreams/livestream_start_button.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/livestreams/livestream_state.dart';
import 'package:mml_admin/view_models/livestreams/edit.dart';
import 'package:mml_admin/views/livestreams/livestream_general_tab.dart';
import 'package:mml_admin/views/livestreams/livestream_note.dart';
import 'package:mml_admin/views/livestreams/livestream_push_tab.dart';
import 'package:mml_admin/views/livestreams/livestream_source_tab.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Form, which creates or edits a livestream with its source, credentials,
/// diagnostics and preview as tabs, shown in a side sheet. A new livestream
/// is created step by step through the tabs.
class LivestreamEditDialog extends StatelessWidget {
  /// Id of the live stream to edit or null if a new live stream should be created.
  final String? id;

  /// Initializes the view for the live stream create/edit dialog.
  const LivestreamEditDialog({super.key, required this.id});

  /// Builds the live stream form.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LivestreamEditDialogViewModel>(
      create: (context) => LivestreamEditDialogViewModel(),
      builder: (context, _) {
        var vm = Provider.of<LivestreamEditDialogViewModel>(
          context,
          listen: false,
        );
        var locales = AppLocalizations.of(context)!;

        return FutureBuilder(
          future: vm.init(context, id),
          builder: (BuildContext context, AsyncSnapshot<bool> snapshot) =>
              Consumer<LivestreamEditDialogViewModel>(
                builder: (context, vm, _) {
                  var loaded = snapshot.data ?? false;
                  var editable = vm.loadedSuccessfully && vm.canEditSource;
                  return Form(
                    key: vm.formKey,
                    child: FormPane(
                      title: id != null || vm.saved
                          ? locales.editLivestream
                          : locales.createLivestream,
                      stepped: loaded && !vm.exists,
                      onClose: vm.loadedSuccessfully
                          ? () => Navigator.pop(context, vm.saved)
                          : null,
                      onSave: editable
                          ? () => saveAndClose(context, vm.save)
                          : null,
                      onSaveNow: editable ? () => vm.save(close: false) : null,
                      actions: loaded && vm.exists && !vm.sourceChanged
                          ? _headerActions(vm)
                          : const [],
                      headerBottom: loaded && vm.exists ? _preview(vm) : null,
                      tabs: loaded ? _tabs(vm) : [],
                      child: snapshot.hasData
                          ? null
                          : const Center(child: CircularProgressIndicator()),
                    ),
                  );
                },
              ),
        );
      },
    );
  }

  List<(Tab, Widget)> _tabs(LivestreamEditDialogViewModel vm) {
    final locales = vm.locales;
    return [
      (Tab(text: locales.general), LivestreamGeneralTab(vm: vm)),
      (Tab(text: locales.livestreamSource), LivestreamSourceTab(vm: vm)),
      if (vm.type.isPush)
        (Tab(text: locales.livestreamPush), LivestreamPushTab(vm: vm)),
      (Tab(text: locales.groups), _groups(vm)),
    ];
  }

  Widget _groups(LivestreamEditDialogViewModel vm) {
    return SelectionChecklist(
      load: vm.getGroups,
      selected: vm.stream.groups,
      editable: vm.canAssignGroups,
      onChanged: (groups) =>
          vm.stream.groups = groups.map((e) => e as Group).toList(),
    );
  }

  /// Creates the buttons in the header, which listen to or watch the
  /// livestream and start or stop it.
  List<Widget> _headerActions(LivestreamEditDialogViewModel vm) {
    final stream = vm.stream;
    return [
      if (vm.whepAddress != null)
        LivestreamListenButton(
          controller: vm.preview,
          url: vm.whepAddress!,
          video: stream.kind == 1,
        ),
      LivestreamStartButton(id: stream.recordId!, state: stream.state),
    ];
  }

  /// Creates the bar below the header with the loudness and the video.
  Widget _preview(LivestreamEditDialogViewModel vm) {
    final stream = vm.stream;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        WkdSpace.s4,
        0,
        WkdSpace.s4,
        WkdSpace.s2,
      ),
      child: vm.sourceChanged
          ? LivestreamNote(vm.locales.livestreamSourceSaveFirst, Symbols.info)
          : LivestreamPreview(
              id: stream.recordId!,
              controller: vm.preview,
              video: stream.kind == 1,
              online: stream.state == LivestreamState.online,
              url: vm.whepAddress,
            ),
    );
  }
}
