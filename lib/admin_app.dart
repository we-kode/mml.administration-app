import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/services/messenger.dart';
import 'services/router.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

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
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      onGenerateTitle: (BuildContext context) =>
          AppLocalizations.of(context)!.appTitle,

      // Specify key for the snackbar at the bottom of the app.
      scaffoldMessengerKey: MessengerService.getInstance().snackbarKey,

      scrollBehavior: MMLAdminScrollBehavior(),

      // Configure theme data.
      theme: ThemeData(colorScheme: lightColorScheme, useMaterial3: true),
      darkTheme: ThemeData(colorScheme: darkColorScheme, useMaterial3: true),
      themeMode: ThemeMode.system,

      // Configure the main navigator of the app.
      navigatorKey: RouterService.getInstance().navigatorKey,
      initialRoute: RouterService.getInstance().initialRoute,
      routes: RouterService.getInstance().routes,

      // Configure the localizations of the app.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],

      builder: buildRoot,
      supportedLocales: const [
        Locale('en', ''),
        Locale('de', ''),
        Locale('ru', ''),
      ],
    );
  }
}
