import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/chip_choices.dart';
import 'package:mml_admin/components/delete_dialog.dart';
import 'package:mml_admin/components/livestream_preview.dart';
import 'package:mml_admin/components/livestream_start_button.dart';
import 'package:mml_admin/components/livestream_state_label.dart';
import 'package:mml_admin/components/vertical_spacer.dart';
import 'package:mml_admin/extensions/livestream_source_type_labels.dart';
import 'package:mml_admin/models/group.dart';
import 'package:mml_admin/models/wkd_status_colors.dart';
import 'package:mml_admin/types/livestream_source_type.dart';
import 'package:mml_admin/types/livestream_state.dart';
import 'package:mml_admin/view_models/livestreams/edit.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Dialog, which creates or edits a livestream with its source, credentials,
/// diagnostics and preview.
class LivestreamEditDialog extends StatelessWidget {
  /// Id of the live stream to edit or null if a new live stream should be created.
  final String? id;

  /// Initializes the view for the live stream create/edit dialog.
  const LivestreamEditDialog({super.key, required this.id});

  /// Builds the live stream create/edit dialog.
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

        return AlertDialog(
          title: Consumer<LivestreamEditDialogViewModel>(
            builder: (context, vm, _) => Text(
              id != null || vm.saved
                  ? locales.editLivestream
                  : locales.createLivestream,
            ),
          ),
          content: SizedBox(
            width: 640,
            child: FutureBuilder(
              future: vm.init(context, id),
              builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
                if (!snapshot.hasData) {
                  return const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [CircularProgressIndicator()],
                  );
                }

                return snapshot.data!
                    ? Consumer<LivestreamEditDialogViewModel>(
                        builder: (context, vm, _) => SingleChildScrollView(
                          padding: const EdgeInsets.only(top: 8),
                          child: _form(context, vm),
                        ),
                      )
                    : Container();
              },
            ),
          ),
          actions: _createActions(context, vm),
        );
      },
    );
  }

  Widget _form(BuildContext context, LivestreamEditDialogViewModel vm) {
    final locales = vm.locales;
    final type = vm.type;
    final source = vm.stream.source!;
    return Form(
      key: vm.formKey,
      child: Column(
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
              labelText: vm.locales.displayName,
              errorMaxLines: 5,
            ),
            onChanged: (String? name) {
              vm.clearBackendErrors(vm.nameField);
              vm.stream.title = name;
            },
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: vm.validateDisplayName,
          ),
          verticalSpacer,
          _section(context, locales.livestreamSource),
          DropdownButtonFormField<LivestreamSourceType>(
            initialValue: type,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: locales.livestreamSourceType,
            ),
            items: [
              for (final value in LivestreamSourceType.values)
                DropdownMenuItem(
                  value: value,
                  child: Text(value.label(locales)),
                ),
            ],
            onChanged: (value) => vm.changeType(value!),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '${type.help(locales)} ${type.delay(locales)}',
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          verticalSpacer,
          ..._sourceFields(context, vm),
          verticalSpacer,
          DropdownButtonFormField<int>(
            key: ValueKey(type.isAudioOnly),
            initialValue: type.isAudioOnly ? 0 : vm.stream.kind ?? 0,
            decoration: InputDecoration(labelText: locales.livestreamKind),
            items: [
              DropdownMenuItem(
                value: 0,
                child: Text(locales.livestreamKindAudio),
              ),
              if (!type.isAudioOnly)
                DropdownMenuItem(
                  value: 1,
                  child: Text(locales.livestreamKindVideo),
                ),
            ],
            onChanged: type.isAudioOnly
                ? null
                : (value) {
                    vm.stream.kind = value;
                    vm.changed();
                  },
          ),
          if (type.canConnectOnDemand)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: source.onDemand,
              title: Text(locales.livestreamOnDemand),
              subtitle: Text(locales.livestreamOnDemandHint),
              onChanged: (value) {
                source.onDemand = value ?? false;
                vm.changed();
              },
            ),
          if (!type.isPush) ...[verticalSpacer, _testRow(context, vm)],
          if (vm.tested && vm.sourceHint != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _note(context, vm.sourceHint!, Symbols.info),
            ),
          if (vm.sourceError != null && !type.isPush)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _note(
                context,
                [vm.errorText(vm.sourceError!), ?vm.sourceHint].join(' '),
                Symbols.error,
                error: true,
              ),
            ),
          if (type.isPush) ..._pushSection(context, vm),
          if (vm.exists) ..._statusSection(context, vm),
          verticalSpacer,
          _section(context, locales.groups),
          ChipChoices(
            loadData: vm.getGroups,
            initialSelectedItems: vm.stream.groups,
            isEditable: vm.canAssignGroups,
            onSelectionChanged: (selectableItems) => vm.stream.groups =
                selectableItems.map((e) => e as Group).toList(),
          ),
        ],
      ),
    );
  }

  List<Widget> _sourceFields(
    BuildContext context,
    LivestreamEditDialogViewModel vm,
  ) {
    final locales = vm.locales;
    final type = vm.type;
    final source = vm.stream.source!;
    final secret = vm.stream.secret!;
    final stored = vm.keepsStoredSecret
        ? locales.livestreamSecretStored
        : vm.stream.hasSecret
        ? locales.livestreamSecretReenter
        : null;

    Widget field(
      String label,
      String? value,
      void Function(String) onChanged, {
      String? hint,
      bool obscure = false,
      bool secret = false,
      String? Function(String?)? validator,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        enabled: vm.canEditSource,
        initialValue: value,
        obscureText: obscure,
        decoration: InputDecoration(
          labelText: label,
          helperText: hint,
          helperMaxLines: 3,
          errorMaxLines: 3,
          suffixIcon: secret && vm.keepsStoredSecret
              ? IconButton(
                  tooltip: locales.livestreamRemoveSecret,
                  icon: const Icon(Symbols.key_off),
                  color: Theme.of(context).colorScheme.error,
                  onPressed: vm.busy
                      ? null
                      : () async {
                          if (await showDeleteDialog(
                            context,
                            message: locales.livestreamRemoveSecretConfirm,
                          )) {
                            await vm.removeSecret();
                          }
                        },
                )
              : null,
        ),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: validator,
        onChanged: (value) {
          onChanged(value);
          vm.changed();
        },
      ),
    );

    if (type.isLocal) {
      final devices = vm.devices ?? [];
      final inputs = vm.deviceInputs;
      String key(List<int>? values) => (values ?? [1]).join(',');
      return [
        if (vm.devices == null)
          const LinearProgressIndicator()
        else if (devices.isEmpty)
          _note(
            context,
            type == LivestreamSourceType.virtualInput
                ? locales.livestreamNoVirtualDevices
                : locales.livestreamNoDevices,
            Symbols.info,
          )
        else ...[
          DropdownButtonFormField<String>(
            initialValue: devices.any((d) => d.device == source.device)
                ? source.device
                : null,
            isExpanded: true,
            decoration: InputDecoration(labelText: locales.livestreamDevice),
            validator: vm.validateDevice,
            items: [
              for (final device in devices)
                DropdownMenuItem(
                  value: device.device,
                  child: Text('${device.name} (${device.device})'),
                ),
            ],
            onChanged: (value) {
              source.device = value;
              source.inputs = [1];
              vm.changed();
            },
          ),
          verticalSpacer,
          DropdownButtonFormField<String>(
            initialValue: key(source.inputs),
            isExpanded: true,
            decoration: InputDecoration(labelText: locales.livestreamInputs),
            items: [
              for (var input = 1; input <= inputs; input++)
                DropdownMenuItem(
                  value: '$input',
                  child: Text(locales.livestreamInputMono(input)),
                ),
              for (var input = 1; input < inputs; input++)
                DropdownMenuItem(
                  value: '$input,${input + 1}',
                  child: Text(locales.livestreamInputStereo(input, input + 1)),
                ),
            ],
            onChanged: (value) {
              source.inputs = value!.split(',').map(int.parse).toList();
              vm.changed();
            },
          ),
        ],
      ];
    }

    if (type.isPush) {
      return [];
    }

    final channelServer = type == LivestreamSourceType.channelServer;
    return [
      field(
        channelServer
            ? locales.livestreamChannelServerUrl
            : locales.livestreamUrl,
        source.url,
        (value) => source.url = value,
        hint: locales.livestreamUrlHint,
        validator: vm.validateUrl,
      ),
      if (vm.sendsSecretOverHttp)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _note(context, locales.livestreamHttpWarning, Symbols.warning),
        ),
      if (channelServer) ...[
        field(
          locales.livestreamApiKey,
          null,
          (value) => secret.token = value,
          hint: stored,
          secret: true,
          obscure: true,
        ),
        _channelField(context, vm),
      ] else ...[
        if (type != LivestreamSourceType.webRtcPull) ...[
          field(
            locales.livestreamUsername,
            null,
            (value) => secret.username = value,
            hint: stored,
            secret: true,
          ),
          field(
            type == LivestreamSourceType.rtspSrtPull
                ? locales.livestreamPasswordOrPassphrase
                : locales.livestreamPassword,
            null,
            (value) => secret.password = value,
            hint: stored,
            secret: true,
            obscure: true,
          ),
        ],
        if (type != LivestreamSourceType.rtspSrtPull)
          field(
            locales.livestreamToken,
            null,
            (value) => secret.token = value,
            hint: stored,
            secret: true,
            obscure: true,
          ),
        if (type.hasTokenName) ...[
          field(
            locales.livestreamHeaderName,
            source.headerName,
            (value) => source.headerName = value,
            hint: locales.livestreamHeaderNameHint,
          ),
          field(
            locales.livestreamQueryName,
            source.queryName,
            (value) => source.queryName = value,
          ),
        ],
      ],
    ];
  }

  Widget _channelField(BuildContext context, LivestreamEditDialogViewModel vm) {
    final locales = vm.locales;
    return FormField<String>(
      initialValue: vm.stream.source!.channel,
      validator: vm.validateChannel,
      builder: (field) => LayoutBuilder(
        builder: (context, constraints) => MenuAnchor(
          onOpen: vm.loadChannels,
          menuChildren: [
            SizedBox(
              width: constraints.maxWidth,
              child: _channelList(context, vm, field),
            ),
          ],
          builder: (context, controller, _) => InkWell(
            onTap: () =>
                controller.isOpen ? controller.close() : controller.open(),
            child: InputDecorator(
              isFocused: controller.isOpen,
              isEmpty: vm.channelLabel == null,
              decoration: InputDecoration(
                labelText: locales.livestreamChannel,
                errorText: field.errorText,
                helperText: vm.channelMissing
                    ? locales.livestreamChannelMissing
                    : null,
                helperMaxLines: 3,
                suffixIcon: const Icon(Symbols.arrow_drop_down),
              ),
              child: Text(
                vm.channelLabel ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _channelList(
    BuildContext context,
    LivestreamEditDialogViewModel vm,
    FormFieldState<String> field,
  ) {
    final locales = vm.locales;
    final channels = vm.channels ?? [];
    final rows =
        channels.length + (vm.loadingChannels || channels.isEmpty ? 1 : 0);
    const rowHeight = 48.0;
    return SizedBox(
      height: min(rows * rowHeight, 320),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 2 * rowHeight) {
            vm.loadMoreChannels();
          }
          return false;
        },
        child: ListView.builder(
          itemCount: rows,
          itemExtent: rowHeight,
          itemBuilder: (context, index) {
            if (index >= channels.length) {
              return MenuItemButton(
                leadingIcon: vm.loadingChannels
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                child: Text(
                  vm.loadingChannels
                      ? locales.livestreamChannelsLoading
                      : vm.sourceError != null
                      ? vm.errorText(vm.sourceError!)
                      : locales.livestreamNoChannels,
                ),
              );
            }

            final channel = channels[index];
            return MenuItemButton(
              onPressed: () {
                vm.chooseChannel(channel);
                field.didChange(channel.id);
              },
              trailingIcon: channel.id == vm.stream.source!.channel
                  ? const Icon(Symbols.check)
                  : null,
              child: Text(
                channel.live
                    ? '${channel.name} · ${locales.livestreamStateOnline}'
                    : channel.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _testRow(BuildContext context, LivestreamEditDialogViewModel vm) {
    final status = Theme.of(context).extension<WkdStatusColors>()!;
    return Row(
      children: [
        if (vm.tested) ...[
          Icon(Symbols.check_circle, color: status.success, size: 18),
          const SizedBox(width: 4),
          Text(
            vm.locales.livestreamTestOk,
            style: TextStyle(color: status.success),
          ),
        ],
        const Spacer(),
        OutlinedButton.icon(
          onPressed: vm.busy || !vm.canEditSource ? null : vm.test,
          icon: vm.busy
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Symbols.network_check),
          label: Text(vm.locales.livestreamTest),
        ),
      ],
    );
  }

  List<Widget> _pushSection(
    BuildContext context,
    LivestreamEditDialogViewModel vm,
  ) {
    final locales = vm.locales;
    if (!vm.exists || vm.typeChanged) {
      return [
        verticalSpacer,
        _note(context, locales.livestreamPushSaveFirst, Symbols.info),
      ];
    }

    final credentials = vm.pushCredentials;
    final password =
        credentials?.password ?? locales.livestreamPasswordPlaceholder;
    final addresses = switch (vm.type) {
      LivestreamSourceType.webRtcPush => [
        (locales.livestreamObs, vm.whipAddress, locales.livestreamObsHint),
      ],
      LivestreamSourceType.icecastPush => [
        (locales.livestreamButt, vm.icecastAddress, locales.livestreamButtHint),
      ],
      _ => [
        (locales.livestreamRtmp, vm.rtmpAddress(password), null),
        (locales.livestreamSrt, vm.srtAddress(password), null),
      ],
    };
    final available = addresses.where((a) => a.$2 != null).toList();
    return [
      verticalSpacer,
      _section(context, locales.livestreamPush),
      if (credentials != null) ...[
        _note(context, locales.livestreamPushShownOnce, Symbols.warning),
        const SizedBox(height: 8),
        _copyRow(context, locales.livestreamPushUser, credentials.username),
        _copyRow(context, locales.livestreamPushPassword, credentials.password),
      ] else
        Text(
          vm.stream.hasPushSecret
              ? locales.livestreamPushExists
              : locales.livestreamPushNone,
        ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          FilledButton.tonal(
            onPressed: vm.busy || !vm.canManageCredentials
                ? null
                : vm.createPushCredentials,
            child: Text(
              vm.stream.hasPushSecret
                  ? locales.livestreamPushRecreate
                  : locales.livestreamPushCreate,
            ),
          ),
          if (vm.stream.hasPushSecret)
            TextButton(
              onPressed: vm.busy || !vm.canManageCredentials
                  ? null
                  : vm.removePushCredentials,
              child: Text(locales.livestreamPushRemove),
            ),
        ],
      ),
      verticalSpacer,
      if (available.isEmpty)
        _note(context, locales.livestreamNoIngest, Symbols.info)
      else
        for (final (label, address, hint) in available) ...[
          _copyRow(context, label, address!),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(hint, style: Theme.of(context).textTheme.bodySmall),
            ),
        ],
    ];
  }

  List<Widget> _statusSection(
    BuildContext context,
    LivestreamEditDialogViewModel vm,
  ) {
    final locales = vm.locales;
    final stream = vm.stream;
    final push = stream.sourceType?.isPush ?? false;
    return [
      verticalSpacer,
      _section(context, locales.livestreamDiagnostics),
      Row(
        children: [
          Expanded(
            child: LivestreamStateLabel(state: stream.state, push: push),
          ),
          Expanded(
            child: Text(
              locales.livestreamListenersInfo(
                stream.listeners,
                stream.fallbackListeners,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Text(
              locales.livestreamRestarts(stream.restarts),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
      if (push && LivestreamStateLabel.waitsForSender(stream.state))
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: _note(
            context,
            locales.livestreamWaitingForSenderHint,
            Symbols.info,
          ),
        ),
      if (stream.lastError != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: SelectableText(
            '${locales.livestreamLastError}: ${stream.lastError}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      verticalSpacer,
      if (vm.sourceChanged)
        _note(context, locales.livestreamSourceSaveFirst, Symbols.info)
      else if (vm.whepAddress != null)
        LivestreamPreview(
          id: stream.recordId!,
          url: vm.whepAddress!,
          video: stream.kind == 1,
          online: stream.state == LivestreamState.online,
          actions: [
            LivestreamStartButton(
              id: stream.recordId!,
              state: stream.state,
              compact: false,
            ),
          ],
        )
      else
        Align(
          alignment: Alignment.centerRight,
          child: LivestreamStartButton(
            id: stream.recordId!,
            state: stream.state,
            compact: false,
          ),
        ),
    ];
  }

  Widget _section(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(title, style: Theme.of(context).textTheme.titleSmall),
  );

  Widget _note(
    BuildContext context,
    String text,
    IconData icon, {
    bool error = false,
  }) {
    final colors = Theme.of(context).colorScheme;
    final status = Theme.of(context).extension<WkdStatusColors>()!;
    final color = error
        ? colors.error
        : icon == Symbols.warning
        ? status.warning
        : colors.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: TextStyle(color: color)),
        ),
      ],
    );
  }

  Widget _copyRow(BuildContext context, String label, String value) {
    final locales = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: Theme.of(context).textTheme.labelLarge),
          ),
          Expanded(child: SelectableText(value, maxLines: 2)),
          IconButton(
            tooltip: locales.livestreamCopy,
            icon: const Icon(Symbols.content_copy),
            onPressed: () => Clipboard.setData(ClipboardData(text: value)),
          ),
        ],
      ),
    );
  }

  /// Creates a list of action widgets that should be shown at the bottom of the
  /// edit dialog.
  List<Widget> _createActions(
    BuildContext context,
    LivestreamEditDialogViewModel vm,
  ) {
    var locales = AppLocalizations.of(context)!;

    return [
      Consumer<LivestreamEditDialogViewModel>(
        builder: (context, value, child) {
          return TextButton(
            onPressed: value.loadedSuccessfully
                ? () => Navigator.pop(context, value.saved)
                : null,
            child: Text(locales.cancel),
          );
        },
      ),
      Consumer<LivestreamEditDialogViewModel>(
        builder: (context, value, child) {
          return Tooltip(
            message: locales.livestreamSaveKeepOpenHint,
            child: TextButton(
              onPressed: value.loadedSuccessfully && value.canEditSource
                  ? () => vm.save(close: false)
                  : null,
              child: Text(locales.livestreamSaveKeepOpen),
            ),
          );
        },
      ),
      Consumer<LivestreamEditDialogViewModel>(
        builder: (context, value, child) {
          return TextButton(
            onPressed: value.loadedSuccessfully && value.canEditSource
                ? vm.save
                : null,
            child: Text(locales.save),
          );
        },
      ),
    ];
  }
}
