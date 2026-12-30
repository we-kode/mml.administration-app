import 'dart:math';

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/components/forms/copy_field.dart';
import 'package:mml_admin/components/livestreams/livestream_listen_button.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/forms/connection_test.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/components/common/inline_status.dart';
import 'package:mml_admin/types/common/inline_status_kind.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/livestreams/livestream_preview.dart';
import 'package:mml_admin/components/livestreams/livestream_start_button.dart';
import 'package:mml_admin/components/livestreams/livestream_state_label.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/components/forms/wkd_secret_field.dart';
import 'package:mml_admin/extensions/livestreams/livestream_source_type_labels.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/livestreams/livestream_source_type.dart';
import 'package:mml_admin/types/livestreams/livestream_state.dart';
import 'package:mml_admin/view_models/livestreams/edit.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

part 'edit_source.dart';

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
                      onSave: editable ? vm.save : null,
                      onSaveNow: editable ? () => vm.save(close: false) : null,
                      actions: loaded && vm.exists && !vm.sourceChanged
                          ? _headerActions(vm)
                          : const [],
                      headerBottom: loaded && vm.exists
                          ? _preview(context, vm)
                          : null,
                      tabs: loaded ? _tabs(context, vm) : [],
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

  List<(Tab, Widget)> _tabs(
    BuildContext context,
    LivestreamEditDialogViewModel vm,
  ) {
    final locales = vm.locales;
    return [
      (Tab(text: locales.general), _general(context, vm)),
      (Tab(text: locales.livestreamSource), _source(context, vm)),
      if (vm.type.isPush)
        (Tab(text: locales.livestreamPush), _push(context, vm)),
      (Tab(text: locales.groups), _groups(vm)),
    ];
  }

  Widget _general(BuildContext context, LivestreamEditDialogViewModel vm) {
    final locales = vm.locales;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vm.stream.migrated) ...[
          _note(context, locales.livestreamMigrated, Symbols.warning),
          verticalSpacer,
        ],
        TextFormField(
          initialValue: vm.stream.title,
          decoration: InputDecoration(
            labelText: vm.locales.displayName.required,
          ),
          onChanged: (String? name) {
            vm.clearBackendErrors(vm.nameField);
            vm.stream.title = name;
          },
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: vm.validateDisplayName,
        ),
        if (vm.exists) ...[
          FormSectionTitle(locales.livestreamDiagnostics),
          _status(context, vm),
        ],
      ],
    );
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

  Widget _status(BuildContext context, LivestreamEditDialogViewModel vm) {
    final locales = vm.locales;
    final stream = vm.stream;
    final push = stream.sourceType?.isPush ?? false;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: WkdSpace.s6,
          runSpacing: WkdSpace.s2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            LivestreamStateLabel(state: stream.state, push: push),
            Text(
              locales.livestreamListenersInfo(
                stream.listeners,
                stream.fallbackListeners,
              ),
            ),
            Text(locales.livestreamRestarts(stream.restarts)),
          ],
        ),
        if (push && LivestreamStateLabel.waitsForSender(stream.state))
          Padding(
            padding: const EdgeInsets.only(top: WkdSpace.s2),
            child: _note(
              context,
              locales.livestreamWaitingForSenderHint,
              Symbols.info,
            ),
          ),
        if (stream.lastError != null)
          Padding(
            padding: const EdgeInsets.only(top: WkdSpace.s2),
            child: SelectableText(
              '${locales.livestreamLastError}: ${stream.lastError}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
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
  Widget _preview(BuildContext context, LivestreamEditDialogViewModel vm) {
    final stream = vm.stream;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        WkdSpace.s4,
        0,
        WkdSpace.s4,
        WkdSpace.s2,
      ),
      child: vm.sourceChanged
          ? _note(context, vm.locales.livestreamSourceSaveFirst, Symbols.info)
          : LivestreamPreview(
              id: stream.recordId!,
              controller: vm.preview,
              video: stream.kind == 1,
              online: stream.state == LivestreamState.online,
              url: vm.whepAddress,
            ),
    );
  }

  /// Shows a [text] with an [icon]; the error, warning and check icons show
  /// it as error, warning and success.
  Widget _note(BuildContext context, String text, IconData icon) {
    return InlineStatus(
      text: text,
      kind: icon == Symbols.error
          ? InlineStatusKind.error
          : icon == Symbols.warning
          ? InlineStatusKind.warning
          : icon == Symbols.check_circle
          ? InlineStatusKind.success
          : InlineStatusKind.info,
    );
  }

  Widget _copyField(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: WkdSpace.s3),
    child: CopyField(label: label, value: value),
  );
}
