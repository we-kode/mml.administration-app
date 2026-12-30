import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/player/transcript_timeline.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/transcript_segment.dart';
import 'package:mml_admin/services/player/record_player.dart';

class _Player extends RecordPlayerService {
  final plays = <(String, Duration)>[];

  _Player()
    : super.withDependencies(
        createPlayer: () => throw UnimplementedError(),
        accessToken: (_) async => null,
        read: (_) async => null,
        showError: (_) {},
      );

  @override
  Future<void> playFrom(String recordId, Duration start) async =>
      plays.add((recordId, start));
}

void main() {
  final segments = [
    TranscriptSegment(start: 0, end: 4, text: 'first'),
    TranscriptSegment(start: 4, end: 9.5, text: 'second'),
    TranscriptSegment(start: 9.5, end: 12, text: 'third'),
  ];

  Future<_Player> show(WidgetTester tester) async {
    var player = _Player();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: TranscriptTimeline(
              recordId: 'r1',
              segments: segments,
              player: player,
            ),
          ),
        ),
      ),
    );
    return player;
  }

  Color? background(WidgetTester tester, String text) {
    var container = tester.widget<Container>(
      find
          .ancestor(of: find.text(text), matching: find.byType(Container))
          .first,
    );
    return (container.decoration as BoxDecoration?)?.color;
  }

  testWidgets('marks the part spoken at the position of the record', (
    tester,
  ) async {
    var player = await show(tester);
    expect(find.text('0:04'), findsOneWidget);
    expect(background(tester, 'second'), isNull);

    player.current.value = 'r1';
    player.position.value = const Duration(seconds: 5);
    await tester.pumpAndSettle();
    expect(background(tester, 'second'), isNotNull);
    expect(background(tester, 'first'), isNull);

    player.current.value = 'other';
    await tester.pumpAndSettle();
    expect(background(tester, 'second'), isNull);
  });

  testWidgets('a click plays the record from the part', (tester) async {
    var player = await show(tester);

    await tester.tap(find.text('third'));

    expect(player.plays, [('r1', const Duration(milliseconds: 9500))]);
  });
}
