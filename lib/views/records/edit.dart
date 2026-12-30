import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/save_and_close.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/player/record_play_button.dart';
import 'package:mml_admin/components/player/record_player_bar.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/view_models/records/edit.dart';
import 'package:mml_admin/views/records/record_metadata_tab.dart';
import 'package:mml_admin/views/records/record_sync_tab.dart';
import 'package:mml_admin/views/records/similar_records_view.dart';
import 'package:mml_admin/views/records/transcript_view.dart';
import 'package:provider/provider.dart';

/// Form of a record of the music lib with its transcript, similar records and
/// synchronization as tabs, shown in a side sheet.
class RecordEditDialog extends StatelessWidget {
  /// Id of the record to be edited.
  final String? recordId;

  /// View model of the form, created by the form if not set.
  final RecordEditViewModel? viewModel;

  /// Initializes the instance.
  const RecordEditDialog({super.key, required this.recordId, this.viewModel});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RecordEditViewModel>(
      create: (context) => viewModel ?? RecordEditViewModel(),
      builder: (context, _) {
        var vm = Provider.of<RecordEditViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return FutureBuilder(
          future: vm.init(context, recordId),
          builder: (BuildContext context, AsyncSnapshot<bool> snapshot) =>
              Consumer<RecordEditViewModel>(
                builder: (context, vm, _) {
                  var loaded = snapshot.data ?? false;
                  return Form(
                    key: vm.formKey,
                    child: FormPane(
                      title: locales.editRecord,
                      reloads: vm.reloads,
                      onClose: vm.loadedSuccessfully
                          ? () => Navigator.pop(context, false)
                          : null,
                      onSave: vm.loadedSuccessfully && vm.canSave
                          ? () => saveAndClose(context, vm.saveRecord)
                          : null,
                      actions: [
                        if (loaded) RecordPlayButton(recordId: recordId!),
                      ],
                      headerBottom: loaded
                          ? RecordPlayerBar(recordId: recordId!)
                          : null,
                      tabs: loaded ? _createTabs(context, vm) : [],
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

  /// Creates the tabs of the loaded record.
  List<(Tab, Widget)> _createTabs(
    BuildContext context,
    RecordEditViewModel vm,
  ) {
    var locales = vm.locales;
    return [
      (
        Tab(text: locales.general),
        RecordMetadataTab(
          vm: vm,
          onSave: () => saveAndClose(context, vm.saveRecord),
        ),
      ),
      (
        Tab(text: locales.groups),
        SelectionChecklist(
          load: vm.getGroups,
          selected: vm.record.groups,
          editable: vm.canAssignGroups,
          onChanged: (groups) =>
              vm.record.groups = groups.map((e) => e as Group).toList(),
        ),
      ),
      if (vm.supportsAi && vm.canViewTranscript)
        (
          Tab(text: locales.transcript),
          TranscriptView(
            recordId: recordId!,
            title: vm.record.title ?? '',
            viewModel: vm.transcript,
          ),
        ),
      if (vm.supportsAi)
        (
          Tab(text: locales.similarRecords),
          SimilarRecordsView(
            recordId: recordId!,
            loader: vm.loadSimilar,
            onOpen: (record) => showSideSheet(
              context: context,
              reopen: true,
              itemId: record.getIdentifier(),
              builder: (context) =>
                  RecordEditDialog(recordId: record.recordId!),
            ),
          ),
        ),
      if (vm.isSyncSupported)
        (Tab(text: locales.syncState), RecordSyncTab(vm: vm)),
    ];
  }
}
