import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/livestreams/listening_indicator.dart';

void main() {
  Widget indicator({required bool disableAnimations}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: const ListeningIndicator(color: Colors.black),
    ),
  );

  testWidgets('shows the still waveform symbol without animations', (
    tester,
  ) async {
    await tester.pumpWidget(indicator(disableAnimations: true));

    expect(find.byIcon(Symbols.graphic_eq), findsOneWidget);
  });

  testWidgets('animates the waveform', (tester) async {
    await tester.pumpWidget(indicator(disableAnimations: false));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byIcon(Symbols.graphic_eq), findsNothing);
    expect(tester.hasRunningAnimations, isTrue);
  });
}
