import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/components/forms/copy_field.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/livestreams/livestream_source_type.dart';
import 'package:mml_admin/view_models/livestreams/edit.dart';
import 'package:mml_admin/views/livestreams/livestream_note.dart';

/// Credentials and addresses, with which a program sends the livestream.
class LivestreamPushTab extends StatelessWidget {
  /// View model of the form.
  final LivestreamEditDialogViewModel vm;

  /// Initializes the widget.
  const LivestreamPushTab({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    final locales = vm.locales;
    if (!vm.exists || vm.typeChanged) {
      return LivestreamNote(locales.livestreamPushSaveFirst, Symbols.info);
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
          LivestreamNote(locales.livestreamPushShownOnce, Symbols.warning),
          verticalSpacer,
          _copy(locales.livestreamPushUser, credentials.username),
          _copy(locales.livestreamPushPassword, credentials.password),
        ] else ...[
          vm.stream.hasPushSecret
              ? LivestreamNote(
                  locales.livestreamPushExists,
                  Symbols.check_circle,
                )
              : LivestreamNote(locales.livestreamPushNone, Symbols.info),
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
          LivestreamNote(locales.livestreamNoIngest, Symbols.info)
        else
          for (final (label, address, _) in available) _copy(label, address!),
      ],
    );
  }

  Widget _copy(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: WkdSpace.s3),
    child: CopyField(label: label, value: value),
  );
}
