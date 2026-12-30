import 'dart:io';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/models/records/record_folder.dart';
import 'package:mml_admin/models/share/share_options.dart';
import 'package:mml_admin/models/share/share_response.dart';
import 'package:mml_admin/services/share/share.dart';
import 'package:mml_admin/views/records/share_dialog.dart';

/// Creates a share link for the records with the [recordIds] and within the
/// [folders] and shows it in a form of a modal side sheet. Asks the admin for the
/// link options first, unless the admin chose to use the defaults.
Future<void> shareRecords(
  BuildContext context, {
  List<String> recordIds = const [],
  List<RecordFolder> folders = const [],
}) async {
  var service = ShareService.getInstance();
  var options = await service.loadDefaults();
  var ask = !await service.useDefaults();
  if (!context.mounted) {
    return;
  }

  var locales = AppLocalizations.of(context)!;
  await showSideSheet<void>(
    context: context,
    modal: true,
    builder: (context) => ShareDialog(
      options: options,
      ask: ask,
      create: (options, useAsDefault) async {
        if (useAsDefault) {
          await service.saveDefaults(options, true);
        }
        return _create(
          service,
          locales,
          recordIds: recordIds,
          folders: folders,
          options: options,
        );
      },
    ),
  );
}

/// Creates the link and returns it, or null, if it failed, after the reason
/// was shown.
Future<ShareResponse?> _create(
  ShareService service,
  AppLocalizations locales, {
  required List<String> recordIds,
  required List<RecordFolder> folders,
  required ShareOptions options,
}) async {
  try {
    return await service.create(
      recordIds: recordIds,
      folders: folders,
      options: options,
    );
  } on DioException catch (e) {
    if (e.response?.statusCode == HttpStatus.badRequest) {
      MessengerService.getInstance().showMessage(
        locales.shareTooMany(ShareOptions.maxRecordsPerLink),
      );
    }
  } catch (_) {
    // Errors are shown by the api service.
  }
  return null;
}
