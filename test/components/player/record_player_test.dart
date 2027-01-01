import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/player/record_cover_player.dart';
import 'package:mml_admin/components/player/record_play_button.dart';
import 'package:mml_admin/components/player/record_player_bar.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/player/record_player.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));
  final player = RecordPlayerService.getInstance();

  void load(String? recordId, {bool playing = false}) {
    player.current.value = recordId;
    player.playing.value = playing;
    player.position.value = const Duration(seconds: 83);
    player.duration.value = const Duration(minutes: 4, seconds: 5);
  }

  tearDown(() => load(null));

  Future<void> show(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    ),
  );

  test('formats durations with hours only when needed', () {
    expect(RecordPlayerBar.format(const Duration(seconds: 83)), '1:23');
    expect(
      RecordPlayerBar.format(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '1:02:03',
    );
  });

  testWidgets('the button pauses only the playing record', (tester) async {
    load('a', playing: true);
    await show(
      tester,
      const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RecordPlayButton(recordId: 'a'),
          RecordPlayButton(recordId: 'b'),
        ],
      ),
    );

    expect(find.byTooltip(locales.pause), findsOneWidget);
    expect(find.byTooltip(locales.play), findsOneWidget);
  });

  testWidgets('the bar shows the times of the loaded record only', (
    tester,
  ) async {
    load('a');
    await show(
      tester,
      const Column(
        children: [
          RecordPlayerBar(recordId: 'a'),
          RecordPlayerBar(recordId: 'b'),
        ],
      ),
    );

    expect(find.text('1:23'), findsOneWidget);
    expect(find.text('4:05'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
  });

  testWidgets('closing the bar of a paused record stops it after the frame', (
    tester,
  ) async {
    load('a');
    await show(tester, const RecordPlayerBar(recordId: 'a'));
    await show(
      tester,
      ValueListenableBuilder<String?>(
        valueListenable: player.current,
        builder: (context, current, _) => Text(current ?? 'none'),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('none'), findsOneWidget);
  });

  testWidgets('the cover shows the play button on hover', (tester) async {
    await show(
      tester,
      const SizedBox.square(
        dimension: 42,
        child: RecordCoverPlayer(recordId: 'a'),
      ),
    );

    expect(find.byType(RecordPlayButton), findsNothing);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(
      location: tester.getCenter(find.byType(RecordCoverPlayer)),
    );
    addTearDown(mouse.removePointer);
    await tester.pump();

    expect(find.byType(RecordPlayButton), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('the cover of the loaded record shows its progress', (
    tester,
  ) async {
    load('a', playing: true);
    await show(
      tester,
      const SizedBox.square(
        dimension: 42,
        child: RecordCoverPlayer(recordId: 'a'),
      ),
    );

    expect(find.byTooltip(locales.pause), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      closeTo(83 / 245, 0.001),
    );
  });
}
