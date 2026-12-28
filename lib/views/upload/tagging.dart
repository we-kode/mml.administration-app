import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/components/lists/item_action.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/models/open_files_filter.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/services/tagging.dart';
import 'package:mml_admin/services/tagging_session.dart';
import 'package:mml_admin/services/upload_formats.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/tagging_state.dart';
import 'package:mml_admin/view_models/main.dart';
import 'package:mml_admin/view_models/page_header.dart';
import 'package:mml_admin/view_models/side_pane.dart';
import 'package:mml_admin/view_models/upload/tagging_list_item.dart';
import 'package:mml_admin/view_models/upload/upload.dart';
import 'package:mml_admin/views/upload/open_files_filter_view.dart';
import 'package:mml_admin/views/upload/tagging_form.dart';
import 'package:mml_admin/views/upload/tagging_start.dart';
import 'package:provider/provider.dart';

/// Raw files of the tagging session, whose metadata are entered in the form
/// next to them.
class TaggingScreen extends StatefulWidget {
  /// Initializes the page.
  const TaggingScreen({super.key});

  /// Shows the tagging session on the upload page or, without one, the form to
  /// start it, if the admin may upload and the server supports it.
  static Future<void> open(MainViewModel vm) async {
    final open = vm.openUpload;
    if (!UploadFormatsService.getInstance().supportsTagging.value ||
        open == null ||
        !await open()) {
      return;
    }

    UploadViewModel.showsTagging.value = true;
    if (TaggingService.getInstance().session.value == null) {
      await TaggingStartDialog.show();
    }
  }

  @override
  State<TaggingScreen> createState() => _TaggingScreenState();
}

class _TaggingScreenState extends State<TaggingScreen> {
  PageHeaderViewModel? _header;
  final OpenFilesFilter _filter = OpenFilesFilter();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _header = Provider.of<PageHeaderViewModel?>(context, listen: false);
  }

  @override
  void dispose() {
    _header?.hide(this);
    _filter.dispose();
    super.dispose();
  }

  Future<bool> _leaveForm() async =>
      await Provider.of<SidePaneController?>(
        context,
        listen: false,
      )?.leave(context) ??
      true;

  Future<void> _startNew() async {
    if (await _leaveForm()) {
      await TaggingStartDialog.show();
    }
  }

  Future<void> _back() async {
    if (await _leaveForm()) {
      UploadViewModel.showsTagging.value = false;
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: TaggingService.getInstance().session,
    builder: (context, session, _) =>
        session == null ? _empty(context) : _session(context, session),
  );

  Widget _empty(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    _header?.show(this, heading: _heading(context, locales));
    return _message(
      context,
      Symbols.audio_file,
      locales.taggingNoSession,
      FilledButton.tonal(onPressed: _startNew, child: Text(locales.taggingNew)),
    );
  }

  Widget _message(
    BuildContext context,
    IconData icon,
    String text, [
    Widget? action,
  ]) {
    var theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(WkdSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: WkdSpace.s4,
          children: [
            Icon(
              icon,
              size: WkdSpace.s12,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }

  Widget _session(BuildContext context, TaggingSession session) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        var locales = AppLocalizations.of(context)!;
        if (session.failed || session.files.isEmpty) {
          _header?.show(
            this,
            heading: _heading(context, locales, session),
            actions: [
              FilledButton.tonalIcon(
                onPressed: _startNew,
                icon: const Icon(Symbols.add),
                label: Text(locales.taggingNew),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (session.loading) const LinearProgressIndicator(),
            Expanded(
              child: session.failed
                  ? _message(
                      context,
                      Symbols.folder_off,
                      locales.taggingFolderFailed(session.folder),
                      _reloadButton(locales, session),
                    )
                  : session.files.isEmpty
                  ? session.loading
                        ? const SizedBox.shrink()
                        : _message(
                            context,
                            Symbols.audio_file,
                            locales.noData,
                            _reloadButton(locales, session),
                          )
                  : _list(locales, session),
            ),
          ],
        );
      },
    );
  }

  Widget _reloadButton(AppLocalizations locales, TaggingSession session) =>
      TextButton.icon(
        onPressed: session.refresh,
        icon: const Icon(Symbols.refresh),
        label: Text(locales.reload),
      );

  /// Creates the content of the page header: the button to go back and the
  /// source folder with the progress or, without a [session], the title.
  Widget _heading(
    BuildContext context,
    AppLocalizations locales, [
    TaggingSession? session,
  ]) {
    var theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: WkdSpace.s2,
      children: [
        IconButton(
          onPressed: _back,
          icon: const Icon(Symbols.arrow_back),
          tooltip: locales.uploadBack,
        ),
        Flexible(
          child: session == null
              ? Text(
                  locales.tagUpload,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge,
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Tooltip(
                      message: session.folder,
                      child: Text(
                        session.folder,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      locales.taggingProgress(
                        session.done,
                        session.files.length,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _list(AppLocalizations locales, TaggingSession session) {
    return AsyncListView(
      key: ObjectKey(session),
      heading: _heading(context, locales, session),
      isLocal: true,
      emptyText: session.done == session.files.length
          ? locales.taggingFinished
          : null,
      addLabel: locales.taggingNew,
      addItem: () async {
        await _startNew();
        return false;
      },
      subfilter: OpenFilesFilterView(filter: _filter),
      onReload: session.refresh,
      // The rows show the progress of their upload themselves.
      refresh: session,
      deleteItems: null,
      itemActions: [
        ItemAction(
          icon: Symbols.undo,
          label: locales.taggingReopen,
          offeredFor: (item) =>
              item is TaggingListItem && item.file.state == TaggingState.done,
          run: <T>(List<T> items) async {
            session.reopen([
              for (var item in items.whereType<TaggingListItem>()) item.file,
            ]);
            return true;
          },
        ),
      ],
      editItem: (item, _) async {
        var file = (item as TaggingListItem).file;
        if (file.state == TaggingState.done) {
          MessengerService.getInstance().showMessage(locales.taggingReopenHint);
        } else if (file.state == TaggingState.uploading) {
          return false;
        } else if (session.selected.value != null) {
          // The open form takes over the file with the entered values.
          session.selected.value = file;
          Provider.of<SidePaneController?>(
            context,
            listen: false,
          )?.mark(file.path);
        } else {
          await showSideSheet(
            context: context,
            itemId: file.path,
            builder: (_) => TaggingForm(session: session, file: file),
          );
        }
        return false;
      },
      loadData: ({filter, offset, take, subfilter}) async {
        var search = filter?.trim().toLowerCase() ?? '';
        var files = [
          for (var file in session.files)
            if ((!_filter.active || file.state != TaggingState.done) &&
                file.name.toLowerCase().contains(search))
              file,
        ];
        // All files are known, so no row is ever loaded later.
        return ModelList(
          [for (var file in files) TaggingListItem(file)],
          0,
          files.length,
        );
      },
    );
  }
}
