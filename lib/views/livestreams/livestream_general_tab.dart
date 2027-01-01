import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/components/livestreams/livestream_state_label.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/livestreams/edit.dart';
import 'package:mml_admin/views/livestreams/livestream_note.dart';

/// Name and state of a livestream.
class LivestreamGeneralTab extends StatelessWidget {
  /// View model of the form.
  final LivestreamEditDialogViewModel vm;

  /// Initializes the widget.
  const LivestreamGeneralTab({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    final locales = vm.locales;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vm.stream.migrated) ...[
          LivestreamNote(locales.livestreamMigrated, Symbols.warning),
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
          _status(context),
        ],
      ],
    );
  }

  Widget _status(BuildContext context) {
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
            child: LivestreamNote(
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
}
