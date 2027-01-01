import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  Future<void> show(WidgetTester tester, Future<String> Function() load) =>
      tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AsyncContent<String>(
              load: load,
              builder: (context, data) => Text(data),
            ),
          ),
        ),
      );

  testWidgets('shows the progress only after a moment and then the data', (
    tester,
  ) async {
    final loading = Completer<String>();
    await show(tester, () => loading.future);

    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    loading.complete('loaded');
    await tester.pump();
    expect(find.text('loaded'), findsOneWidget);
  });

  testWidgets('shows a failure, which can be loaded again', (tester) async {
    var loads = 0;
    await show(tester, () async {
      if (loads++ == 0) {
        throw Exception('offline');
      }
      return 'loaded';
    });
    await tester.pump();

    expect(find.text(locales.loadFailed), findsOneWidget);

    await tester.tap(find.text(locales.reload));
    await tester.pump();
    await tester.pump();

    expect(find.text('loaded'), findsOneWidget);
    expect(loads, 2);
  });

  testWidgets('frames the progress and the failure', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AsyncContent<String>(
            load: () async => throw Exception('offline'),
            frame: (context, state) => Column(
              children: [
                const Text('frame'),
                Expanded(child: state),
              ],
            ),
            builder: (context, data) => Text(data),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('frame'), findsOneWidget);
    expect(find.text(locales.loadFailed), findsOneWidget);
  });

  testWidgets('loads again in a new language and keeps the content meanwhile', (
    tester,
  ) async {
    final locale = ValueNotifier(const Locale('en'));
    addTearDown(locale.dispose);
    final loads = <Completer<String>>[];
    await tester.pumpWidget(
      ValueListenableBuilder<Locale>(
        valueListenable: locale,
        builder: (context, value, _) => MaterialApp(
          locale: value,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (screen) => AsyncContent<String>(
                load: () {
                  final load = Completer<String>();
                  loads.add(load);
                  return load.future.then(
                    (_) => AppLocalizations.of(screen)!.reload,
                  );
                },
                builder: (context, data) => Text(data),
              ),
            ),
          ),
        ),
      ),
    );
    loads.last.complete('');
    await tester.pumpAndSettle();
    expect(find.text('Reload'), findsOneWidget);

    locale.value = const Locale('de');
    await tester.pump();
    expect(loads, hasLength(2));
    expect(find.text('Reload'), findsOneWidget);

    loads.last.complete('');
    await tester.pumpAndSettle();
    expect(find.text('Neu laden'), findsOneWidget);
  });
}
