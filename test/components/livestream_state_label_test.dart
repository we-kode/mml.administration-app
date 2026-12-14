import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/livestream_state_label.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/types/livestream_state.dart';

void main() {
  Future<void> show(WidgetTester tester, LivestreamState state, bool push) =>
      tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: const [lightStatusColors]),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Center(
            child: LivestreamStateLabel(state: state, push: push),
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
}
