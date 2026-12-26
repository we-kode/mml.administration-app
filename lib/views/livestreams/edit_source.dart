part of 'edit.dart';

extension _LivestreamSourceTabs on LivestreamEditDialog {
  /// Creates the choice of the source type with the help and the delay of
  /// the chosen type below.
  Widget _typeField(BuildContext context, LivestreamEditDialogViewModel vm) {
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

  Widget _source(BuildContext context, LivestreamEditDialogViewModel vm) {
    final locales = vm.locales;
    final type = vm.type;
    final source = vm.stream.source!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _typeField(context, vm),
        verticalSpacer,
        ..._sourceFields(context, vm),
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
        if (!type.isPush) ...[verticalSpacer, _testRow(context, vm)],
        if (vm.tested && vm.sourceHint != null)
          Padding(
            padding: const EdgeInsets.only(top: WkdSpace.s2),
            child: _note(context, vm.sourceHint!, Symbols.info),
          ),
      ],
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
        spaced(_note(context, locales.livestreamHttpWarning, Symbols.warning)),
      if (channelServer) ...[
        secretField(locales.livestreamApiKey, (value) => secret.token = value),
        spaced(_channelField(context, vm)),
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
                labelText: locales.livestreamChannel.required,
                errorText: field.errorText,
                helperText: vm.channelMissing
                    ? locales.livestreamChannelMissing
                    : null,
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
    const rowHeight = WkdSpace.s12;
    return SizedBox(
      height: min(rows * rowHeight, WkdSpace.s4 * 20),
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
                        dimension: WkdSpace.s4,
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

  Widget _push(BuildContext context, LivestreamEditDialogViewModel vm) {
    final locales = vm.locales;
    if (!vm.exists || vm.typeChanged) {
      return _note(context, locales.livestreamPushSaveFirst, Symbols.info);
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
    final busy = vm.busy || !vm.canManageCredentials;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormSectionTitle(
          locales.livestreamPushCredentials,
          info: locales.livestreamPushCredentialsInfo,
        ),
        if (credentials != null) ...[
          _note(context, locales.livestreamPushShownOnce, Symbols.warning),
          verticalSpacer,
          _copyField(locales.livestreamPushUser, credentials.username),
          _copyField(locales.livestreamPushPassword, credentials.password),
        ] else ...[
          vm.stream.hasPushSecret
              ? _note(
                  context,
                  locales.livestreamPushExists,
                  Symbols.check_circle,
                )
              : _note(context, locales.livestreamPushNone, Symbols.info),
          verticalSpacer,
        ],
        Wrap(
          spacing: WkdSpace.s2,
          runSpacing: WkdSpace.s2,
          children: [
            FilledButton.tonal(
              onPressed: busy ? null : vm.createPushCredentials,
              child: Text(
                vm.stream.hasPushSecret
                    ? locales.livestreamPushRecreate
                    : locales.livestreamPushCreate,
              ),
            ),
            if (vm.stream.hasPushSecret)
              TextButton(
                onPressed: busy ? null : vm.removePushCredentials,
                child: Text(locales.livestreamPushRemove),
              ),
          ],
        ),
        FormSectionTitle(
          locales.livestreamPushAddresses,
          info: available.length == 1 ? available.single.$3 : null,
        ),
        if (available.isEmpty)
          _note(context, locales.livestreamNoIngest, Symbols.info)
        else
          for (final (label, address, _) in available)
            _copyField(label, address!),
      ],
    );
  }
}
