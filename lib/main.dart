import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl_standalone.dart';
import 'package:mml_admin/manager/image_cache_manager.dart';
import 'package:mml_admin/services/settings/appearance.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:window_manager/window_manager.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'admin_app.dart';

class MMLHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) {
        // Ignore bad certificates in debug mode!
        if (kReleaseMode) {
          final messenger = MessengerService.getInstance();
          messenger.showMessage(messenger.badCertificate);
        }
        return !kReleaseMode;
      };
  }
}

/// Runs the admin application.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await findSystemLocale();
  final appearance = AppearanceService.getInstance();
  await appearance.init();

  const windowSize = Size(1600, 900);
  final window = WindowManager.instance.getCurrent();
  if (window != null) {
    Future<void> updateTitle() async =>
        window.title = (await AppLocalizations.delegate.load(
          appearance.resolvedLocale,
        )).appTitle;
    await updateTitle();
    appearance.addListener(updateTitle);
    window.minimumSize = windowSize.toNative();
    window.setSize(windowSize.toNative(), false);
    window.center();
  }

  HttpOverrides.global = MMLHttpOverrides();

  var pkgInfo = await PackageInfo.fromPlatform();
  SettingsViewModel.version = pkgInfo.version;
  await ImageCacheManager.init();
  runApp(const AdminApp());
}
