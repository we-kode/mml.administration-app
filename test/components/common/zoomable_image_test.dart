import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/zoomable_image.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget image) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(child: SizedBox.square(dimension: 112, child: image)),
      ),
    ),
  );

  testWidgets('enlarges on click and closes on the next click', (tester) async {
    await pump(
      tester,
      ZoomableImage(image: const ColoredBox(color: Colors.blue)),
    );
    await tester.tap(find.byType(ZoomableImage));
    await tester.pumpAndSettle();
    final enlarged = tester.getSize(find.byType(ClipRRect).last);
    expect(enlarged.width, greaterThan(112));

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(ClipRRect), findsNothing);
  });

  testWidgets('the enlarged image follows its data and closes without it', (
    tester,
  ) async {
    final data = ValueNotifier<String?>('first');
    addTearDown(data.dispose);
    await pump(
      tester,
      ZoomableImage.live(
        listenable: data,
        builder: (_) => data.value == null ? null : Text(data.value!),
      ),
    );
    await tester.tap(find.byType(ZoomableImage));
    await tester.pumpAndSettle();

    data.value = 'second';
    await tester.pump();
    expect(find.text('second'), findsNWidgets(2));

    data.value = null;
    await tester.pumpAndSettle();
    expect(find.byType(ClipRRect), findsNothing);
  });
}
