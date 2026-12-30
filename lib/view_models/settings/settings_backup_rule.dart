import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/backup/backup_display.dart';
import 'package:mml_admin/extensions/backup/backup_template.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/backup/backup_part.dart';
import 'package:mml_admin/models/backup/backup_preview.dart';
import 'package:mml_admin/models/backup/backup_rule.dart';
import 'package:mml_admin/models/backup/backup_settings.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/types/backup/backup_template.dart';

/// View model of the form for the folders and file names of the backup.
class SettingsBackupRuleViewModel extends ChangeNotifier {
  /// Largest number of folders, limited by the server.
  static const int maxFolders = 10;

  final BackupService _service;
  final Duration _delay;
  Timer? _timer;
  int _request = 0;
  bool _disposed = false;

  /// Locales of the application.
  late AppLocalizations locales;

  /// The edited rule.
  late BackupRule rule;

  /// Identifies the folders, so their fields keep their state, when another
  /// folder is deleted. New ones replace all fields.
  List<Object> folderKeys = [];

  /// Identifies the field of the file name.
  Object fileNameKey = Object();

  /// Whether the rule is loaded.
  bool isLoaded = false;

  /// Example of a path or null, as long as there is none.
  BackupPreview? preview;

  /// Initializes the view model. The [service] and the [delay], after which
  /// the preview is loaded, can be passed for tests.
  SettingsBackupRuleViewModel({
    BackupService? service,
    Duration delay = const Duration(milliseconds: 250),
  }) : _service = service ?? BackupService.getInstance(),
       _delay = delay;

  /// Loads the rule.
  Future<bool> init(BuildContext context) async {
    locales = AppLocalizations.of(context)!;
    try {
      _show((await _service.settings()).rule);
      return true;
    } catch (_) {
      // The error is shown by the api service.
      return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }

  /// Replaces the rule with the one of the [template].
  void apply(BackupTemplate template) {
    _show(template.rule(locales.localeName));
    notifyListeners();
  }

  /// Changes the [parts] of the folder at the [index].
  void changeFolder(int index, List<BackupPart> parts) =>
      _change(folders: [...rule.folders]..[index] = parts);

  /// Adds an empty folder.
  void addFolder() {
    folderKeys = [...folderKeys, Object()];
    _change(folders: [...rule.folders, const []]);
  }

  /// Deletes the folder at the [index].
  void removeFolder(int index) {
    folderKeys = [...folderKeys]..removeAt(index);
    _change(folders: [...rule.folders]..removeAt(index));
  }

  /// Changes the [parts] of the file name.
  void changeFileName(List<BackupPart> parts) => _change(fileName: parts);

  /// Changes the [language] of the names of months and days of the week.
  void changeLanguage(String language) => _change(language: language);

  /// Saves the rule. Returns whether it was saved.
  Future<bool> save() async {
    try {
      await _service.save(BackupSettings(rule: rule));
      return true;
    } catch (_) {
      // The error is shown by the api service.
      return false;
    }
  }

  void _show(BackupRule rule) {
    this.rule = rule;
    isLoaded = true;
    folderKeys = [for (var _ in rule.folders) Object()];
    fileNameKey = Object();
    _schedulePreview();
  }

  void _change({
    List<List<BackupPart>>? folders,
    List<BackupPart>? fileName,
    String? language,
  }) {
    var hadNames = rule.usesNames;
    rule = BackupRule(
      folders: folders ?? rule.folders,
      fileName: fileName ?? rule.fileName,
      language: language ?? rule.language,
    );
    // The first name uses the language of the app.
    if (!hadNames && rule.usesNames) {
      rule = BackupRule(
        folders: rule.folders,
        fileName: rule.fileName,
        language: locales.localeName,
      );
    }
    _schedulePreview();
    notifyListeners();
  }

  void _schedulePreview() {
    _timer?.cancel();
    _timer = Timer(_delay, _loadPreview);
  }

  Future<void> _loadPreview() async {
    if (rule.fileName.isEmpty) {
      return;
    }

    var request = ++_request;
    try {
      var loaded = await _service.preview(rule, {
        'date': DateFormat(
          'yyyy-MM-dd',
          'en',
        ).format(BackupPartDisplay.sampleDate),
        'trackNumber': BackupPartDisplay.sampleTrack,
        'session': BackupPartDisplay.sampleSession,
        'sessionName': locales.backupSessionName,
        'genre': locales.genre,
        'title': locales.title,
        'artist': locales.artist,
        'album': locales.album,
        'language': locales.language,
        'fileName': 'R_0001',
      });
      if (!_disposed && request == _request) {
        preview = loaded;
        notifyListeners();
      }
    } catch (_) {
      // The error is shown by the api service, the last preview is kept.
    }
  }
}
