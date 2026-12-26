import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/side_pane.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/side_pane.dart';

void main() {
  testWidgets('keeps the page visible to screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = SidePaneController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Row(
            children: [
              Expanded(
                child: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => controller.open<void>(
                      context,
                      (context) => const Text('Form'),
                    ),
                    child: const Text('Page'),
                  ),
                ),
              ),
              SidePane(controller: controller),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Page'));
    await tester.pumpAndSettle();

    expect(_labels(tester), containsAll(['Form', 'Page']));
    semantics.dispose();
  });
}

List<String> _labels(WidgetTester tester) {
  final labels = <String>[];
  bool visit(SemanticsNode node) {
    labels.add(node.label);
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return labels;
}
