import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/filter/wkd_search_bar.dart';
import 'package:mml_admin/extensions/backup/backup_display.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/backup/backup_entry.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/backup/backup_link_exception.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/backup/backup_link_error.dart';

/// Dialog to choose an MP3 file of the backup folder of the server. It is
/// closed with the path of the clicked file.
class BackupFileDialog extends StatefulWidget {
  /// Folder shown first. If it does not exist, the next existing folder above
  /// it is shown.
  final String folder;

  /// The service, which lists the folders.
  final BackupService service;

  /// Initializes the dialog.
  const BackupFileDialog({
    super.key,
    required this.folder,
    required this.service,
  });

  @override
  State<BackupFileDialog> createState() => _BackupFileDialogState();
}

class _BackupFileDialogState extends State<BackupFileDialog> {
  final TextEditingController _search = TextEditingController();
  late String _folder = widget.folder;
  List<BackupEntry>? _entries;
  BackupLinkError? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _open(_folder);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static String _parent(String path) =>
      path.contains('/') ? path.substring(0, path.lastIndexOf('/')) : '';

  String _path(BackupEntry entry) =>
      _folder.isEmpty ? entry.name : '$_folder/${entry.name}';

  Future<void> _open(String folder) async {
    var request = ++_request;
    _search.clear();
    setState(() {
      _entries = null;
      _error = null;
    });
    BackupLinkError? error;
    List<BackupEntry>? entries;
    try {
      entries = await widget.service.browse(folder);
      while (entries == null && folder.isNotEmpty) {
        folder = _parent(folder);
        entries = await widget.service.browse(folder);
      }
    } on BackupLinkException catch (e) {
      error = e.error;
    }
    if (mounted && request == _request) {
      setState(() {
        _folder = folder;
        _entries = entries ?? const [];
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    return AlertDialog(
      title: Text(locales.backupChooseFile),
      content: SizedBox(
        width: WkdSize.pane,
        height: WkdSize.dialog,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: WkdSpace.s2,
          children: [
            Text(locales.backupChooseFileInfo),
            WkdSearchBar(
              controller: _search,
              onChanged: (_) => setState(() {}),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: _folder.isEmpty
                      ? null
                      : () => _open(_parent(_folder)),
                  icon: const Icon(Symbols.arrow_upward),
                  tooltip: locales.backupFolderUp,
                ),
                Expanded(
                  child: Tooltip(
                    message: '/$_folder',
                    child: Text(
                      '/$_folder',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(child: _list(locales)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(locales.cancel),
        ),
      ],
    );
  }

  Widget _list(AppLocalizations locales) {
    if (_entries == null) {
      return const Center(child: CircularProgressIndicator());
    }

    var query = _search.text.trim().toLowerCase();
    var entries = [
      for (var entry in _entries!)
        if (entry.name.toLowerCase().contains(query)) entry,
    ];
    if (entries.isEmpty) {
      return Center(
        child: Text(
          _error?.message(locales) ?? locales.backupFolderEmpty,
          textAlign: TextAlign.center,
        ),
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: ListView.builder(
        itemCount: entries.length,
        itemBuilder: (context, index) {
          var entry = entries[index];
          return ListTile(
            enabled: !entry.isLinked,
            leading: Icon(entry.isFolder ? Symbols.folder : Symbols.audio_file),
            title: Tooltip(
              message: entry.name,
              child: Text(
                entry.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            subtitle: entry.isLinked ? Text(locales.backupFileLinked) : null,
            onTap: () => entry.isFolder
                ? _open(_path(entry))
                : Navigator.pop(context, _path(entry)),
          );
        },
      ),
    );
  }
}
