import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/dashed_border.dart';
import 'package:mml_admin/components/upload/upload_drop_target.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/view_models/upload/upload_list_item.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/services/upload.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/components/upload/upload_option_card.dart';
import 'package:mml_admin/models/shortcut_keys.dart';
import 'package:mml_admin/services/upload_formats.dart';
import 'package:mml_admin/theme/wkd_breakpoint.dart';
import 'package:mml_admin/view_models/main.dart';
import 'package:mml_admin/view_models/upload/upload.dart';
import 'package:mml_admin/views/upload/tagging.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/views/records/upload.dart';

/// Page with the ways to upload files, an area to drop them and the queue of
/// the uploads, or with the tagging session.
class UploadScreen extends StatelessWidget {
  /// Initializes the page.
  const UploadScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ValueListenableBuilder(
      valueListenable: UploadViewModel.showsTagging,
      builder: (context, showsTagging, _) =>
          showsTagging ? const TaggingScreen() : _uploads(context),
    ),
  );

  Widget _uploads(BuildContext context) {
    var service = UploadService.getInstance();
    var formats = UploadFormatsService.getInstance();
    return ListenableBuilder(
      listenable: Listenable.merge([
        service,
        formats.extensions,
        formats.supportsTagging,
      ]),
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
              child: DashedBorder(
                color: Theme.of(context).colorScheme.outline,
                radius: WkdShape.large,
                child: Padding(
                  padding: const EdgeInsets.all(WkdSpace.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: WkdSpace.s4,
                    children: [
                      _options(context, formats.supportsTagging.value),
                      _dropHint(context, formats.extensions.value),
                    ],
                  ),
                ),
              ),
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
                isLocal: true,
                showAddButton: false,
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
    );
  }

  /// Returns the ways to upload next to each other or, in a narrow window,
  /// below each other.
  Widget _options(BuildContext context, bool supportsTagging) {
    var locales = AppLocalizations.of(context)!;
    var keys = '${ShortcutKeys.primary(locales)} ${ShortcutKeys.alt}';
    var cards = [
      UploadOptionCard(
        icon: Symbols.file_upload,
        title: locales.uploadFiles,
        info: locales.uploadFilesInfo,
        keys: '$keys U',
        onPressed: () =>
            RecordUploadDialog.pickAndShow(RecordsViewModel.pickFiles(locales)),
      ),
      UploadOptionCard(
        icon: Symbols.drive_folder_upload,
        title: locales.uploadFolder,
        info: locales.uploadFolderInfo,
        keys: '$keys D',
        onPressed: () => RecordUploadDialog.pickAndShow(
          RecordsViewModel.pickFolder(locales),
        ),
      ),
      if (supportsTagging)
        UploadOptionCard(
          icon: Symbols.sell,
          title: locales.tagUpload,
          info: locales.tagUploadInfo,
          keys: '$keys A',
          onPressed: () => TaggingScreen.open(
            Provider.of<MainViewModel>(context, listen: false),
          ),
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth < WkdBreakpoint.medium
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: WkdSpace.s2,
              children: cards,
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: WkdSpace.s4,
                children: [for (var card in cards) Expanded(child: card)],
              ),
            ),
    );
  }

  /// Returns the hint, that files can be dropped on the area.
  Widget _dropHint(BuildContext context, List<String> formats) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(locales.uploadDrop, style: theme.textTheme.bodyLarge),
        Text(
          locales.uploadFormats(formats.join(', ')),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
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
