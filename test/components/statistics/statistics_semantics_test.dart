import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/statistics/heatmap_grid.dart';
import 'package:mml_admin/components/statistics/kpi_tile.dart';
import 'package:mml_admin/components/statistics/statistics_section.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_heatmap_cell.dart';
import 'package:mml_admin/types/statistics/heatmap_layout.dart';
import 'package:mml_admin/types/statistics/statistics_metric.dart';

import '../../util/semantics_recorder.dart';

void main() {
  final binding = SemanticsRecordingBinding();
  setUpAll(() => initializeDateFormatting('en'));

  setUp(() {
    binding.tree.clear();
    binding.orphans.clear();
  });

  Future<void> hoverTooltips(WidgetTester tester, Widget child) async {
    final semantics = tester.ensureSemantics();
    await tester.binding.setSurfaceSize(const Size(1600, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
    await tester.pumpAndSettle();

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    final tooltips = find.byType(Tooltip);
    final count = tooltips.evaluate().length;
    for (final index in {0, 1, count ~/ 2, count - 2, count - 1}) {
      await mouse.moveTo(tester.getCenter(tooltips.at(index)));
      await tester.pump(const Duration(seconds: 2));
    }
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    await mouse.removePointer();
    semantics.dispose();
  }

  testWidgets('hovering the key figures keeps all nodes in the tree', (
    tester,
  ) async {
    await hoverTooltips(
      tester,
      Wrap(
        children: [
          for (var i = 0; i < 4; i++)
            KpiTile(
              label: 'Figure $i',
              value: '$i',
              icon: Icons.add,
              description: 'Description $i',
              share: i.isEven ? 0.5 : null,
            ),
        ],
      ),
    );

    expect(binding.orphans, isEmpty);
  });

  testWidgets('hovering the heatmap keeps all nodes in the tree', (
    tester,
  ) async {
    await hoverTooltips(
      tester,
      StatisticsSection(
        title: 'Heatmap',
        child: HeatmapGrid(
          cells: [StatisticsHeatmapCell(row: 1, column: 8, plays: 5)],
          layout: HeatmapLayout.weekdayHour,
          metric: StatisticsMetric.listeners,
        ),
      ),
    );

    expect(binding.orphans, isEmpty);
  });
}
