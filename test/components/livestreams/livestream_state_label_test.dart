import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/livestreams/livestream_state_label.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/types/livestreams/livestream_state.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    LivestreamState state,
    bool push, {
    bool pill = false,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(extensions: const [lightStatusColors]),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Center(
        child: LivestreamStateLabel(state: state, push: push, pill: pill),
      ),
    ),
  );

  testWidgets('a source sending to MML waits for its sender', (tester) async {
    await show(tester, LivestreamState.connecting, true);
    expect(find.text('Waiting for sender'), findsOneWidget);

    await show(tester, LivestreamState.offline, true);
    expect(find.text('Waiting for sender'), findsOneWidget);

    await show(tester, LivestreamState.online, true);
    expect(find.text('Live'), findsOneWidget);
  });

  testWidgets('a pulled source connects', (tester) async {
    await show(tester, LivestreamState.connecting, false);

    expect(find.text('Connecting'), findsOneWidget);
  });

  testWidgets('a pill shows a live state as LIVE and others by name', (
    tester,
  ) async {
    await show(tester, LivestreamState.online, false, pill: true);
    expect(find.text('● LIVE'), findsOneWidget);

    await show(tester, LivestreamState.stopped, false, pill: true);
    expect(find.text('Stopped'), findsOneWidget);
  });
}
