import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/sub_navigation.dart';

void main() {
  testWidgets('long labels are shortened and show their full text as tooltip', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              SubNavigation(
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                children: [
                  NavigationDrawerDestination(
                    icon: const Icon(Symbols.settings),
                    label: SubNavigation.label(
                      'Connection settings of this very long category',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final text = tester.widget<Text>(find.textContaining('Connection'));
    expect(text.overflow, TextOverflow.ellipsis);
    expect(
      find.byTooltip('Connection settings of this very long category'),
      findsOneWidget,
    );
  });
}
