import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/dashed_border.dart';
import 'package:mml_admin/components/upload/upload_drop_target.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/view_models/upload/upload_list_item.dart';
import 'package:mml_admin/components/upload/uploading_animation.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/services/upload.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/views/records/upload.dart';

/// Page with an area to drop or pick MP3 files and folders and the queue of
/// the uploads.
class UploadScreen extends StatelessWidget {
  /// Initializes the page.
  const UploadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var service = UploadService.getInstance();
    return Scaffold(
      body: ListenableBuilder(
        listenable: service,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WkdSpace.s6,
                WkdSpace.s2,
                WkdSpace.s6,
                WkdSpace.s4,
              ),
              child: UploadDropTarget(
                onDrop: RecordUploadDialog.showDropped,
                child: _dropzone(context, service.running),
              ),
            ),
            if (service.items.isEmpty)
              _empty(context)
            else ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s6),
                child: _queueHeader(context, service),
              ),
              Expanded(
                child: AsyncListView(
                  refresh: service,
                  deleteItems: null,
                  editItem: null,
                  loadData: ({filter, offset, take, subfilter}) async {
                    var search = filter?.trim().toLowerCase() ?? '';
                    var items = [
                      for (var item in service.items)
                        if (item.name.toLowerCase().contains(search))
                          UploadListItem(item),
                    ];
                    return ModelList(items, 0, items.length);
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _dropzone(BuildContext context, bool running) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    return DashedBorder(
      color: theme.colorScheme.outline,
      radius: WkdShape.large,
      child: Padding(
        padding: const EdgeInsets.all(WkdSpace.s8),
        child: Column(
          children: [
            SizedBox.square(
              dimension: WkdSpace.s16,
              child: running
                  ? const UploadAnimation()
                  : Icon(
                      Symbols.upload,
                      size: WkdSpace.s12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
            ),
            const SizedBox(height: WkdSpace.s3),
            Text(
              locales.uploadDrop,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            Text(
              locales.uploadOrPick,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: WkdSpace.s4),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: WkdSpace.s2,
              runSpacing: WkdSpace.s2,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => RecordUploadDialog.pickAndShow(
                    RecordsViewModel.pickFiles(locales),
                  ),
                  icon: const Icon(Symbols.file_upload),
                  label: Text(locales.uploadFiles),
                ),
                TextButton.icon(
                  onPressed: () => RecordUploadDialog.pickAndShow(
                    RecordsViewModel.pickFolder(locales),
                  ),
                  icon: const Icon(Symbols.drive_folder_upload),
                  label: Text(locales.uploadFolder),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty(BuildContext context) {
    return Text(
      AppLocalizations.of(context)!.uploadQueueEmpty,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }

  Widget _queueHeader(BuildContext context, UploadService service) {
    var locales = AppLocalizations.of(context)!;
    var total = service.items.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                locales.uploadProgress(service.finished, total),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (service.running)
              TextButton.icon(
                onPressed: service.cancel,
                icon: const Icon(Symbols.cancel),
                label: Text(locales.uploadCancel),
              )
            else
              TextButton.icon(
                onPressed: service.clear,
                icon: const Icon(Symbols.clear_all),
                label: Text(locales.uploadClear),
              ),
          ],
        ),
        if (service.running) ...[
          const SizedBox(height: WkdSpace.s2),
          LinearProgressIndicator(value: service.finished / total),
        ],
        const SizedBox(height: WkdSpace.s2),
      ],
    );
  }
}
