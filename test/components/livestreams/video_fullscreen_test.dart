import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/livestreams/livestream_preview_controller.dart';
import 'package:mml_admin/components/livestreams/livestream_video_player.dart';
import 'package:mml_admin/components/livestreams/video_fullscreen.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));
  final url = Uri.parse('https://localhost/whep');

  Future<void> open(WidgetTester tester) async {
    final controller = LivestreamPreviewController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => VideoFullscreen.show(context, controller, url),
            child: const Text('form'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('form'));
    await tester.pumpAndSettle();
    expect(find.byType(VideoFullscreen), findsOneWidget);
  }

  testWidgets('shows the play and leave buttons of the player', (tester) async {
    await open(tester);

    final player = find.byType(LivestreamVideoPlayer);
    expect(tester.widget<LivestreamVideoPlayer>(player).fullscreen, isTrue);
    expect(find.byTooltip(locales.livestreamPlay), findsOneWidget);
    expect(find.byTooltip(locales.livestreamFullscreenExit), findsOneWidget);
  });

  testWidgets('the leave button leaves the full screen', (tester) async {
    await open(tester);

    await tester.tap(find.byTooltip(locales.livestreamFullscreenExit));
    await tester.pumpAndSettle();

    expect(find.byType(VideoFullscreen), findsNothing);
    expect(find.text('form'), findsOneWidget);
  });

  testWidgets('Esc leaves the full screen', (tester) async {
    await open(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byType(VideoFullscreen), findsNothing);
  });
}
