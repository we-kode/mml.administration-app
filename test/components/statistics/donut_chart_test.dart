import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/statistics/donut_chart.dart';
import 'package:mml_admin/components/statistics/kpi_tile.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(body: child),
    ),
  );

  testWidgets('names each part with its number and share', (tester) async {
    await pump(
      tester,
      const DonutChart(
        parts: [
          (label: 'iOS', value: 1, color: Colors.blue),
          (label: 'Android', value: 3, color: Colors.green),
        ],
      ),
    );

    expect(find.text('4'), findsOneWidget);
    expect(find.text('1 · 25%'), findsOneWidget);
    expect(find.text('3 · 75%'), findsOneWidget);
  });

  testWidgets('shows no chart without any value', (tester) async {
    await pump(
      tester,
      const DonutChart(parts: [(label: 'iOS', value: 0, color: Colors.blue)]),
    );

    expect(find.text('iOS'), findsNothing);
  });

  testWidgets('a share keeps the height of the tile', (tester) async {
    Future<double> height(Widget tile) async {
      await pump(tester, Align(alignment: Alignment.topLeft, child: tile));
      return tester.getSize(find.byType(KpiTile)).height;
    }

    const plain = KpiTile(
      label: 'a',
      value: '1',
      icon: Icons.add,
      description: 'd',
    );
    const ring = KpiTile(
      label: 'a',
      value: '1',
      icon: Icons.add,
      description: 'd',
      share: 0.5,
    );
    final trend = KpiTile(
      label: 'a',
      value: '1',
      icon: Icons.add,
      description: 'd',
      trend: const [1, 3, 2],
    );

    final chart = KpiTile(
      label: 'a',
      value: '2',
      icon: Icons.add,
      description: 'd',
      chart: const DonutChart(
        compact: true,
        showLegend: false,
        parts: [
          (label: 'iOS', value: 1, color: Colors.blue),
          (label: 'Android', value: 1, color: Colors.green),
        ],
      ),
      content: const DonutChart(
        compact: true,
        showRing: false,
        parts: [
          (label: 'iOS', value: 1, color: Colors.blue),
          (label: 'Android', value: 1, color: Colors.green),
        ],
      ),
    );

    final expected = await height(plain);
    expect(await height(ring), expected);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(await height(trend), expected);
    expect(await height(chart), expected);
    expect(find.text('1 · 50%'), findsNWidgets(2));
  });
}
