import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_route.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/common/messenger.dart';

void main() {
  Future<(NavigatorState, FormRoute<bool>)> open(
    WidgetTester tester, {
    bool keepOpen = true,
  }) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        scaffoldMessengerKey: MessengerService.getInstance().snackbarKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(body: Text('list')),
      ),
    );
    final route = FormRoute<bool>(
      keepOpen: keepOpen,
      builder: (context) => const Scaffold(body: Text('form')),
    );
    navigator.currentState!.push(route);
    await tester.pumpAndSettle();
    return (navigator.currentState!, route);
  }

  testWidgets('saving changes keeps the form open and confirms it', (
    tester,
  ) async {
    final (navigator, route) = await open(tester);
    route.dirty = true;

    navigator.pop(true);
    await tester.pumpAndSettle();

    expect(find.text('form'), findsOneWidget);
    expect(route.saves.value, 1);
    expect(route.dirty, isFalse);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('closes without changes and without keeping open', (
    tester,
  ) async {
    var (navigator, _) = await open(tester);
    navigator.pop(true);
    await tester.pumpAndSettle();
    expect(find.text('list'), findsOneWidget);

    final (other, route) = await open(tester, keepOpen: false);
    route.dirty = true;
    other.pop(true);
    await tester.pumpAndSettle();
    expect(find.text('list'), findsOneWidget);
  });
}
