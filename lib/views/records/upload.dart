import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/models/group.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/services/upload_formats.dart';
import 'package:mml_admin/view_models/records/upload.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Form, shown in a side sheet, which selects the groups of the records to
/// upload and adds the files to the upload queue.
class RecordUploadDialog extends StatelessWidget {
  /// Paths of the files and folders to upload.
  final List<String> paths;

  /// Creates the view model of the form; tests pass their own.
  final RecordsUploadDialogViewModel Function()? createViewModel;

  /// Initializes the form for the files and folders of the [paths].
  const RecordUploadDialog({
    super.key,
    required this.paths,
    this.createViewModel,
  });

  /// Shows the form for the [paths] on the main navigator, so it stays open
  /// even if the calling screen was closed.
  static Future<void> show(List<String> paths) {
    return showSideSheet(
      context: RouterService.getInstance().navigatorKey.currentContext!,
      builder: (BuildContext context) => RecordUploadDialog(paths: paths),
    );
  }

  /// Shows the form for the dropped [paths] of folders and audio files. Other
  /// files are skipped with a message.
  static Future<void> showDropped(List<String> paths) async {
    var skipped = [
      for (var path in paths)
        if (!FileSystemEntity.isDirectorySync(path) &&
            !UploadFormatsService.getInstance().accepts(path))
          path,
    ];
    if (skipped.isNotEmpty) {
      var context = RouterService.getInstance().navigatorKey.currentContext!;
      MessengerService.getInstance().showMessage(
        AppLocalizations.of(context)!.uploadUnsupported(
          skipped.map((path) => path.split(RegExp(r'[\\/]')).last).join(', '),
        ),
      );
    }

    var uploadable = [
      for (var path in paths)
        if (!skipped.contains(path)) path,
    ];
    if (uploadable.isNotEmpty) {
      await show(uploadable);
    }
  }

  /// Shows the form for the paths, which [picked] returns. Returns whether
  /// paths were picked.
  static Future<bool> pickAndShow(Future<List<String>> picked) async {
    var paths = await picked;
    if (paths.isEmpty) {
      return false;
    }

    await show(paths);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RecordsUploadDialogViewModel>(
      create: (context) =>
          createViewModel?.call() ?? RecordsUploadDialogViewModel(),
      builder: (context, _) {
        var vm = Provider.of<RecordsUploadDialogViewModel>(
          context,
          listen: false,
        );
        var locales = AppLocalizations.of(context)!;

        return FutureBuilder(
          future: vm.load(),
          builder: (BuildContext context, AsyncSnapshot<bool> snapshot) =>
              FormPane(
                title: locales.uploadNavigation,
                saveLabel: locales.uploadStart,
                requireChange: false,
                onClose: () => Navigator.pop(context),
                onSave: () {
                  unawaited(vm.upload(paths));
                  Navigator.pop(context);
                },
                child: snapshot.hasData
                    ? SelectionChecklist(
                        label: locales.selectGroups,
                        load: () async =>
                            ModelList(vm.groups, 0, vm.groups.length),
                        selected: vm.selectedGroups,
                        editable: vm.canAssignGroups,
                        onChanged: (items) =>
                            vm.selectedGroups = items.cast<Group>(),
                      )
                    : const Center(child: CircularProgressIndicator()),
              ),
        );
      },
    );
  }
}
