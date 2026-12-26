import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/upload/upload_item_tile.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/services/upload.dart';

/// Button in the page header, which shows the state of the upload queue and
/// opens a menu with the latest files. Hidden while the queue is empty.
class UploadIndicator extends StatelessWidget {
  /// Opens the upload page or null, if the admin cannot open it.
  final VoidCallback? onOpen;

  /// The queue, the instance of the [UploadService] by default.
  final UploadService? service;

  /// Initializes the button.
  const UploadIndicator({super.key, this.onOpen, this.service});

  @override
  Widget build(BuildContext context) {
    var queue = service ?? UploadService.getInstance();
    var locales = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: queue,
      builder: (context, _) {
        var items = queue.items;
        if (items.isEmpty) {
          return const SizedBox.shrink();
        }

        var remaining = items.length - queue.finished;
        return MenuAnchor(
          menuChildren: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WkdSpace.s4,
                WkdSpace.s3,
                WkdSpace.s4,
                WkdSpace.s2,
              ),
              child: Text(
                locales.uploadProgress(queue.finished, items.length),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            SizedBox(
              width: _menuWidth,
              child: Column(
                children: [
                  for (var item in items.reversed.take(_shownItems))
                    UploadItemTile(item: item),
                ],
              ),
            ),
            const Divider(),
            if (onOpen != null)
              MenuItemButton(
                leadingIcon: const Icon(Symbols.open_in_new),
                onPressed: onOpen,
                child: Text(locales.uploadOpen),
              ),
            if (queue.running)
              MenuItemButton(
                leadingIcon: const Icon(Symbols.cancel),
                onPressed: queue.cancel,
                child: Text(locales.uploadCancel),
              )
            else
              MenuItemButton(
                leadingIcon: const Icon(Symbols.clear_all),
                onPressed: queue.clear,
                child: Text(locales.uploadClear),
              ),
          ],
          builder: (context, controller, _) {
            var colors = Theme.of(context).colorScheme;
            var failed = !queue.running && queue.errors > 0;
            return Tooltip(
              message: locales.uploads,
              child: ActionChip(
                side: BorderSide.none,
                backgroundColor: failed
                    ? colors.errorContainer
                    : colors.primaryContainer,
                avatar: Icon(
                  queue.running
                      ? Symbols.upload
                      : failed
                      ? Symbols.error
                      : Symbols.cloud_done,
                  color: failed
                      ? colors.onErrorContainer
                      : colors.onPrimaryContainer,
                ),
                label: Text(
                  queue.running
                      ? locales.uploadRunning(
                          remaining,
                          (queue.progress * 100).round(),
                        )
                      : failed
                      ? '${queue.errors}'
                      : locales.uploadDone,
                  style: TextStyle(
                    color: failed
                        ? colors.onErrorContainer
                        : colors.onPrimaryContainer,
                  ),
                ),
                onPressed: () =>
                    controller.isOpen ? controller.close() : controller.open(),
              ),
            );
          },
        );
      },
    );
  }
}

/// Number of the latest files shown in the menu.
const int _shownItems = 5;

/// Width of the menu (24rem).
const double _menuWidth = WkdSpace.s4 * 24;
