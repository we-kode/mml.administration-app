import 'dart:math';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/livestreams/edit.dart';

/// Field to choose the channel of a channel server, whose channels are loaded page
/// by page.
class LivestreamChannelField extends StatelessWidget {
  /// View model of the form.
  final LivestreamEditDialogViewModel vm;

  /// Initializes the widget.
  const LivestreamChannelField({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    final locales = vm.locales;
    return FormField<String>(
      initialValue: vm.stream.source!.channel,
      validator: vm.validateChannel,
      builder: (field) => LayoutBuilder(
        builder: (context, constraints) => MenuAnchor(
          onOpen: vm.loadChannels,
          menuChildren: [
            SizedBox(width: constraints.maxWidth, child: _list(field)),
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

  Widget _list(FormFieldState<String> field) {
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
}
