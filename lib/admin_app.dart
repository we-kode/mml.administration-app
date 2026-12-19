import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/appearance.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/types/app_language.dart';
import 'services/router.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/records/overview.dart';

/// Scroll behavior overrides default behavior, so drag scrolls can be made by mouse on windows system.
class MMLAdminScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.unknown,
  };
}

/// Administration application for My Media Lib.
class AdminApp extends StatelessWidget {
  /// Initializes the instance.
  const AdminApp({super.key});

  /// Wraps the [child] of the app, so the app shows the busy cursor while a
  /// file or folder picker opens and packages, which still use the material
  /// library of the Flutter SDK, get the theme and localizations of the app.
  static Widget buildRoot(BuildContext context, Widget? child) {
    return ValueListenableBuilder<bool>(
      valueListenable: RecordsViewModel.isPicking,
      builder: (context, isPicking, bridge) => Stack(
        fit: StackFit.expand,
        children: [
          bridge!,
          if (isPicking)
            const MouseRegion(
              cursor: SystemMouseCursors.wait,
              opaque: true,
              child: SizedBox.expand(),
            ),
        ],
      ),
      // ignore: deprecated_member_use
      child: MaterialUiCompatibilityBridge(child: child!),
    );
  }

  /// Creates the app with the necessary configurations.
  @override
  Widget build(BuildContext context) {
    final appearance = AppearanceService.getInstance();
    return ListenableBuilder(
      listenable: appearance,
      builder: (context, _) => _buildApp(appearance),
    );
  }

  Widget _buildApp(AppearanceService appearance) {
    final router = RouterService.getInstance();
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      onGenerateTitle: (BuildContext context) =>
          AppLocalizations.of(context)!.appTitle,

      // Specify key for the snackbar at the bottom of the app.
      scaffoldMessengerKey: MessengerService.getInstance().snackbarKey,

      scrollBehavior: MMLAdminScrollBehavior(),

      // Configure theme data.
      theme: appearance.theme(Brightness.light),
      darkTheme: appearance.theme(Brightness.dark),
      themeMode: appearance.themeMode,
      locale: appearance.language.locale,

      // Configure the main navigator of the app.
      navigatorKey: router.navigatorKey,
      initialRoute: router.initialRoute,
      routes: router.routes,
      // By default Flutter also opens the main view below the login.
      onGenerateInitialRoutes: (name) => [
        MaterialPageRoute<void>(
          settings: RouteSettings(name: name),
          builder: router.routes[name]!,
        ),
      ],

      // Configure the localizations of the app.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],

      builder: buildRoot,
      supportedLocales: AppLanguage.supportedLocales,
    );
  }
}
