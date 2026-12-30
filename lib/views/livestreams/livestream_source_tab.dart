import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/inline_status.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/components/forms/connection_test.dart';
import 'package:mml_admin/components/forms/wkd_secret_field.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/extensions/livestreams/livestream_source_type_labels.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/common/inline_status_kind.dart';
import 'package:mml_admin/types/livestreams/livestream_source_type.dart';
import 'package:mml_admin/view_models/livestreams/edit.dart';
import 'package:mml_admin/views/livestreams/livestream_channel_field.dart';
import 'package:mml_admin/views/livestreams/livestream_note.dart';

/// Type, address, credentials and test of the source of a livestream.
class LivestreamSourceTab extends StatelessWidget {
  /// View model of the form.
  final LivestreamEditDialogViewModel vm;

  /// Initializes the widget.
  const LivestreamSourceTab({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    final locales = vm.locales;
    final type = vm.type;
    final source = vm.stream.source!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _typeField(context),
        verticalSpacer,
        ..._sourceFields(context),
        DropdownButtonFormField<int>(
          key: ValueKey(type.isAudioOnly),
          initialValue: type.isAudioOnly ? 0 : vm.stream.kind ?? 0,
          decoration: InputDecoration(
            labelText: locales.livestreamKind.required,
          ),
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
          WkdSwitchTile(
            contentPadding: EdgeInsets.zero,
            value: source.onDemand,
            title: Text(locales.livestreamOnDemand),
            subtitle: Text(locales.livestreamOnDemandHint),
            onChanged: (value) {
              source.onDemand = value;
              vm.changed();
            },
          ),
        if (!type.isPush) ...[verticalSpacer, _testRow(context)],
        if (vm.tested && vm.sourceHint != null)
          Padding(
            padding: const EdgeInsets.only(top: WkdSpace.s2),
            child: LivestreamNote(vm.sourceHint!, Symbols.info),
          ),
      ],
    );
  }

  /// Creates the choice of the source type with the help and the delay of
  /// the chosen type below.
  Widget _typeField(BuildContext context) {
    final locales = vm.locales;
    return DropdownButtonFormField<LivestreamSourceType>(
      initialValue: vm.type,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: locales.livestreamSourceType.required,
        helperText: '${vm.type.help(locales)} ${vm.type.delay(locales)}',
      ),
      items: [
        for (final value in LivestreamSourceType.values)
          DropdownMenuItem(value: value, child: Text(value.label(locales))),
      ],
      onChanged: vm.canEditSource
          ? (value) => value == null ? null : vm.changeType(value)
          : null,
    );
  }

  List<Widget> _sourceFields(BuildContext context) {
    final locales = vm.locales;
    final type = vm.type;
    final source = vm.stream.source!;
    final secret = vm.stream.secret!;
    final reenter = !vm.keepsStoredSecret && vm.stream.hasSecret
        ? locales.livestreamSecretReenter
        : null;

    Widget spaced(Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: WkdSpace.s3),
      child: child,
    );

    Widget field(
      String label,
      String? value,
      void Function(String) onChanged, {
      String? hint,
      String? Function(String?)? validator,
    }) => spaced(
      TextFormField(
        enabled: vm.canEditSource,
        initialValue: value,
        decoration: InputDecoration(labelText: label, helperText: hint),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: validator,
        onChanged: (value) {
          onChanged(value);
          vm.changed();
        },
      ),
    );

    Widget secretField(
      String label,
      void Function(String) onChanged, {
      bool obscure = true,
    }) => spaced(
      WkdSecretField(
        enabled: vm.canEditSource && !vm.busy,
        stored: vm.keepsStoredSecret,
        obscure: obscure,
        decoration: InputDecoration(labelText: label, helperText: reenter),
        removeLabel: locales.livestreamRemoveSecret,
        onRemove: () async {
          if (await showDeleteDialog(
            context,
            message: locales.livestreamRemoveSecretConfirm,
          )) {
            await vm.removeSecret();
          }
        },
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
          LivestreamNote(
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
            decoration: InputDecoration(
              labelText: locales.livestreamDevice.required,
            ),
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
        (channelServer
                ? locales.livestreamChannelServerUrl
                : locales.livestreamUrl)
            .required,
        source.url,
        (value) => source.url = value,
        hint: locales.livestreamUrlHint,
        validator: vm.validateUrl,
      ),
      if (vm.sendsSecretOverHttp)
        spaced(LivestreamNote(locales.livestreamHttpWarning, Symbols.warning)),
      if (channelServer) ...[
        secretField(locales.livestreamApiKey, (value) => secret.token = value),
        spaced(LivestreamChannelField(vm: vm)),
      ] else ...[
        if (type != LivestreamSourceType.webRtcPull) ...[
          secretField(
            locales.livestreamUsername,
            (value) => secret.username = value,
            obscure: false,
          ),
          secretField(
            type == LivestreamSourceType.rtspSrtPull
                ? locales.livestreamPasswordOrPassphrase
                : locales.livestreamPassword,
            (value) => secret.password = value,
          ),
        ],
        if (type != LivestreamSourceType.rtspSrtPull)
          secretField(locales.livestreamToken, (value) => secret.token = value),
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

  Widget _testRow(BuildContext context) {
    final error = vm.sourceError;
    return ConnectionTest(
      label: vm.locales.livestreamTest,
      testing: vm.busy,
      onTest: vm.canEditSource ? vm.test : null,
      result: vm.tested
          ? InlineStatus(
              text: vm.locales.livestreamTestOk,
              kind: InlineStatusKind.success,
            )
          : error != null
          ? InlineStatus(
              text: [vm.errorText(error), ?vm.sourceHint].join(' '),
              kind: InlineStatusKind.error,
            )
          : null,
    );
  }
}
