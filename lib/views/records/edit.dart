import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/required_label.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/components/forms/ai_suggestion_button.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/components/forms/language_field.dart';
import 'package:mml_admin/components/forms/tag_field.dart';
import 'package:mml_admin/components/common/progress_ring.dart';
import 'package:mml_admin/components/player/record_play_button.dart';
import 'package:mml_admin/components/player/record_player_bar.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/components/common/cover_image.dart';
import 'package:mml_admin/components/library/cover_frame.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/models/record_validation.dart';
import 'package:mml_admin/views/library/select_cover_dialog.dart';
import 'package:flutter/services.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';
import 'package:mml_admin/models/federation/transfer_progress.dart';
import 'package:mml_admin/models/ai/ai_status.dart';
import 'package:mml_admin/models/group.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_status_colors.dart';
import 'package:mml_admin/services/ai.dart';
import 'package:mml_admin/services/library.dart';
import 'package:mml_admin/view_models/records/edit.dart';
import 'package:mml_admin/views/records/record_backup_view.dart';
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

  static final AiService _aiService = AiService.getInstance();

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
              ValueListenableBuilder<AiStatus?>(
                valueListenable: _aiService.status,
                builder: (context, status, _) => Consumer<RecordEditViewModel>(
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
                            ? vm.saveRecord
                            : null,
                        actions: [
                          if (loaded) RecordPlayButton(recordId: recordId!),
                        ],
                        headerBottom: loaded
                            ? RecordPlayerBar(recordId: recordId!)
                            : null,
                        tabs: loaded ? _createTabs(context, vm, status) : [],
                        child: snapshot.hasData
                            ? null
                            : const Center(child: CircularProgressIndicator()),
                      ),
                    );
                  },
                ),
              ),
        );
      },
    );
  }

  /// Creates the tabs of the loaded record.
  List<(Tab, Widget)> _createTabs(
    BuildContext context,
    RecordEditViewModel vm,
    AiStatus? status,
  ) {
    var locales = vm.locales;
    return [
      (
        Tab(text: locales.general),
        // The context below the form reports the changes made without typing.
        Builder(builder: (context) => _createEditForm(context, vm)),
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
      if (status != null && vm.canViewTranscript)
        (
          Tab(text: locales.transcript),
          TranscriptView(
            recordId: recordId!,
            title: vm.record.title ?? '',
            viewModel: vm.transcript,
          ),
        ),
      if (status != null)
        (
          Tab(text: locales.similarRecords),
          SimilarRecordsView(
            recordId: recordId!,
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
        (Tab(text: locales.syncState), _createSyncSection(context, vm)),
    ];
  }

  /// Creates the form with the metadata, the cover and the backup.
  Widget _createEditForm(BuildContext context, RecordEditViewModel vm) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!vm.isEditable) ...[
          _notOwnedBanner(context, vm),
          const SizedBox(height: WkdSpace.s4),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cover(context, vm),
            const SizedBox(width: WkdSpace.s4),
            Expanded(
              child: _column([_trackField(vm), _titleField(context, vm)]),
            ),
          ],
        ),
        verticalSpacer,
        _tagField(
          vm,
          RecordValidationKeys.artist,
          vm.locales.artist,
          vm.record.artist,
          vm.getArtists,
          (value) => vm.record.artist = value,
        ),
        verticalSpacer,
        _tagField(
          vm,
          RecordValidationKeys.album,
          vm.locales.album,
          vm.record.album,
          vm.getAlbums,
          (value) => vm.record.album = value,
        ),
        verticalSpacer,
        _tagField(
          vm,
          RecordValidationKeys.genre,
          vm.locales.genre,
          vm.record.genre,
          vm.getGenres,
          vm.changeGenre,
        ),
        verticalSpacer,
        LanguageField(
          key: ValueKey(vm.languageRevision),
          label: vm.label(RecordValidationKeys.language, vm.locales.language),
          validator: (value) =>
              vm.validate(RecordValidationKeys.language, value),
          value: vm.record.language,
          load: vm.getLanguages,
          enabled: vm.canEditMetadata,
          suffix: vm.suggestions.language
              ? AiSuggestionButton(
                  tooltip: vm.locales.aiSuggestLanguage,
                  busyTooltip: vm.locales.aiSuggestingLanguage,
                  busy: vm.suggestingLanguage,
                  onPressed: () => _suggest(context, vm.suggestLanguage),
                )
              : null,
          onChanged: (value) {
            vm.clearBackendErrors(RecordValidationKeys.language);
            vm.record.language = value;
          },
          onSubmitted: vm.saveRecord,
        ),
        WkdSwitchTile(
          contentPadding: EdgeInsets.zero,
          title: Text(vm.locales.makeUndeletable),
          value: vm.record.locked ?? false,
          onChanged: vm.canLock ? (value) => vm.lock() : null,
        ),
        if (vm.backup case var backup?) ...[
          FormSectionTitle(vm.locales.backup),
          RecordBackupView(viewModel: backup),
        ],
      ],
    );
  }

  /// Size of the cover (7rem).
  static const double _coverSize = WkdSpace.s4 * 7;

  Widget _column(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) verticalSpacer,
        children[i],
      ],
    ],
  );

  Widget _tagField(
    RecordEditViewModel vm,
    String key,
    String label,
    String? value,
    Future<ModelList> Function(String text) load,
    ValueChanged<String> onChanged,
  ) => TagField(
    label: vm.label(key, label),
    validator: (value) => vm.validate(key, value),
    value: value,
    load: load,
    enabled: vm.canEditMetadata,
    onChanged: (value) {
      vm.clearBackendErrors(key);
      onChanged(value);
    },
    onSubmitted: vm.saveRecord,
  );

  Widget _trackField(RecordEditViewModel vm) => TextFormField(
    initialValue: (vm.record.trackNumber ?? 0) > 0
        ? '${vm.record.trackNumber}'
        : '',
    enabled: vm.canChangeTrackNumber,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: InputDecoration(
      labelText: vm.label(RecordValidationKeys.number, vm.locales.trackNumber),
    ),
    autovalidateMode: AutovalidateMode.always,
    validator: vm.validateTrackNumber,
    onChanged: (value) {
      vm.clearBackendErrors(RecordValidationKeys.number);
      vm.record.trackNumber = int.tryParse(value) ?? 0;
    },
    onFieldSubmitted: (_) => vm.saveRecord(),
  );

  Widget _titleField(BuildContext context, RecordEditViewModel vm) =>
      TextFormField(
        controller: vm.title,
        onFieldSubmitted: (_) => vm.saveRecord(),
        enabled: vm.canEditMetadata,
        decoration: InputDecoration(
          labelText: vm.locales.title.required,
          suffixIcon: vm.suggestions.title
              ? AiSuggestionButton(
                  tooltip: vm.locales.aiSuggestTitle,
                  busyTooltip: vm.locales.aiSuggestingTitle,
                  busy: vm.suggestingTitle,
                  onPressed: () => _suggest(context, vm.suggestTitle),
                )
              : null,
        ),
        onSaved: (value) => vm.record.title = value,
        onChanged: (value) {
          vm.clearBackendErrors(RecordValidationKeys.title);
          vm.record.title = value;
        },
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: vm.validateTitle,
      );

  /// Runs the [suggest] of the AI and marks the form as changed, if it filled
  /// the field.
  Future<void> _suggest(
    BuildContext context,
    Future<bool> Function() suggest,
  ) async {
    if (await suggest() && context.mounted) {
      FormPane.markChanged(context);
    }
  }

  /// Runs the [change] of the cover and marks the form as changed.
  Future<void> _changeCover(
    BuildContext context,
    Future<void> Function() change,
  ) async {
    await change();
    if (context.mounted) {
      FormPane.markChanged(context);
    }
  }

  Widget _coverImage(BuildContext context, RecordEditViewModel vm) =>
      vm.newCover != null
      ? Image.memory(vm.newCover!, fit: BoxFit.cover)
      : vm.chosenCover != null
      ? CoverImage(vm.chosenCover!.fileName, fit: BoxFit.cover)
      : vm.record.getAvatar(context)!;

  /// Creates the cover with the menu to change or remove it.
  Widget _cover(BuildContext context, RecordEditViewModel vm) {
    String? validate(Object? _) => vm.canChangeCover
        ? vm.validate(RecordValidationKeys.cover, vm.hasCover ? 'cover' : null)
        : null;
    var error = validate(null);
    return FormField<Object>(
      validator: validate,
      builder: (field) => SizedBox(
        width: _coverSize,
        child: Column(
          spacing: WkdSpace.s1,
          children: [
            CoverFrame(
              image: vm.hasCover ? _coverImage(context, vm) : null,
              size: _coverSize,
              actions: vm.canChangeCover
                  ? _coverActions(context, vm)
                  : const [],
            ),
            if (error != null)
              Text(
                error,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<(IconData, String, VoidCallback)> _coverActions(
    BuildContext context,
    RecordEditViewModel vm,
  ) => [
    if (LibraryService.getInstance().supported.value)
      (
        Symbols.imagesmode,
        vm.locales.coverFromLibrary,
        () async {
          var cover = await showDialog<Cover>(
            context: context,
            builder: (context) => const SelectCoverDialog(),
          );
          if (cover != null && context.mounted) {
            await _changeCover(context, () async => vm.chooseCover(cover));
          }
        },
      ),
    (
      Symbols.upload,
      vm.locales.uploadImage,
      () => _changeCover(context, vm.pickCover),
    ),
    if (vm.hasCover)
      (
        Symbols.hide_image,
        vm.locales.removeCover,
        () => _changeCover(context, vm.removeCover),
      ),
  ];

  Widget _notOwnedBanner(BuildContext context, RecordEditViewModel vm) {
    var status = Theme.of(context).extension<WkdStatusColors>()!;
    return Container(
      padding: const EdgeInsets.all(WkdSpace.s3),
      decoration: BoxDecoration(
        color: status.warningContainer,
        borderRadius: BorderRadius.circular(WkdShape.medium),
      ),
      child: Row(
        children: [
          Icon(Symbols.warning, color: status.onWarningContainer),
          const SizedBox(width: WkdSpace.s3),
          Expanded(
            child: Text(
              vm.locales.notOwned(vm.record.ownerInstance ?? ''),
              style: TextStyle(color: status.onWarningContainer),
            ),
          ),
        ],
      ),
    );
  }

  /// Creates the synchronization section: the origin of a received record or
  /// the partners an own record was sent to and the problems.
  Widget _createSyncSection(BuildContext context, RecordEditViewModel vm) {
    var format = DateFormat.yMd().add_Hm();
    var problems = vm.sync.problems
        .map(
          (problem) => ListTile(
            dense: true,
            leading: Icon(
              Symbols.sync_problem,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(vm.locales.syncProblemWith(problem.instance)),
            subtitle: Text(
              [
                if (problem.error?.isNotEmpty ?? false) problem.error!,
                problem.failed || problem.nextAttemptAt == null
                    ? vm.locales.syncProblemFailed
                    : vm.locales.syncProblemRetry(
                        format.format(problem.nextAttemptAt!.toLocal()),
                      ),
              ].join('\n'),
            ),
          ),
        )
        .toList();

    if (!vm.isEditable) {
      var received = vm.sync.links
          .where((link) => link.direction == SyncDirection.incoming)
          .firstOrNull;
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(SyncDirection.icon(SyncDirection.incoming)),
        title: Text(vm.locales.receivedFrom(vm.record.ownerInstance ?? '')),
        subtitle: received != null
            ? Text(format.format(received.syncedAt.toLocal()))
            : null,
      );
    }

    var sent = vm.sync.links
        .where((link) => link.direction == SyncDirection.outgoing)
        .map(
          (link) => ListTile(
            dense: true,
            leading: Icon(SyncDirection.icon(SyncDirection.outgoing)),
            title: Text(link.instance ?? ''),
            subtitle: Text(format.format(link.syncedAt.toLocal())),
          ),
        )
        .toList();
    var transfers = vm.sync.transfers.map((transfer) {
      var fraction = transferFraction(transfer.transferred, transfer.size);
      return ListTile(
        dense: true,
        leading: fraction == null
            ? const Icon(Symbols.sync)
            : ProgressRing(value: fraction),
        title: Text(transfer.instance),
        subtitle: fraction == null
            ? Text(
                vm.locales.transferWaiting(
                  format.format(transfer.nextAttemptAt.toLocal()),
                ),
              )
            : null,
      );
    }).toList();
    var exclusions = vm.sync.exclusions
        .map(
          (exclusion) => ListTile(
            dense: true,
            leading: const Icon(Symbols.sync_disabled),
            title: Text(exclusion.instance),
            subtitle: Text(
              vm.locales.syncRevokedAt(
                format.format(exclusion.createdAt.toLocal()),
              ),
            ),
          ),
        )
        .toList();
    var button = !vm.canSync
        ? const SizedBox.shrink()
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (vm.sentTo.isNotEmpty)
                IconButton(
                  onPressed: vm.revokeSync,
                  icon: const Icon(Symbols.sync_disabled),
                  tooltip: vm.locales.revokeSync,
                ),
              IconButton(
                onPressed: vm.synchronize,
                icon: const Icon(Symbols.sync),
                tooltip: vm.locales.synchronize,
              ),
            ],
          );
    var details = [...problems, ...transfers, ...sent, ...exclusions];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                details.isEmpty
                    ? vm.locales.syncState
                    : [
                        if (sent.isNotEmpty)
                          vm.locales.syncSentCount(sent.length),
                        if (transfers.isNotEmpty)
                          vm.locales.syncPendingCount(transfers.length),
                        if (problems.isNotEmpty)
                          vm.locales.syncProblemCount(problems.length),
                        if (exclusions.isNotEmpty)
                          vm.locales.syncRevokedCount(exclusions.length),
                      ].join(' · '),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            button,
          ],
        ),
        ...details,
      ],
    );
  }
}
