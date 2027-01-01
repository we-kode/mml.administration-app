import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:shimmer/shimmer.dart';

class _Item extends ModelBase {
  final int index;

  _Item(this.index);

  @override
  String getDisplayDescription() => 'Item $index';

  @override
  dynamic getIdentifier() => index;

  @override
  String? getSubtitle(BuildContext context) =>
      index >= 100 ? 'Subtitle $index' : null;

  @override
  List<ModelBase>? getTags() => index >= 100 ? [] : null;
}

void main() {
  const count = 400;

  Future<void> show(
    WidgetTester tester,
    Future<ModelList> Function(int offset, int take) load, {
    bool covered = false,
  }) async {
    Route<void> page(Widget child) =>
        PageRouteBuilder(pageBuilder: (_, _, _) => child);
    final list = AsyncListView(
      availableTags: ModelList([Group(id: 'g', name: 'Group')], 0, 1),
      onChangedAvailableTags: (item, tags) async {},
      deleteItems: <T>(List<T> items) async => false,
      editItem: (item, subfilter) async => false,
      loadData: ({String? filter, int? offset, int? take, subfilter}) =>
          load(offset!, take!),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        onGenerateRoute: (_) => page(list),
        onGenerateInitialRoutes: (_) => [
          page(list),
          if (covered) page(const Scaffold(body: Text('Top'))),
        ],
      ),
    );
  }

  ModelList window(int offset, int take) => ModelList(
    [for (var i = offset; i < (offset + take).clamp(0, count); i++) _Item(i)],
    offset,
    count,
  );

  testWidgets('shows loading rows, when the first load has no items', (
    tester,
  ) async {
    await show(tester, (offset, take) async => ModelList([], offset, count));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(Shimmer), findsWidgets);
  });

  testWidgets('rows taller than the first rows are not clipped', (
    tester,
  ) async {
    await show(tester, (offset, take) async => window(offset, take));
    await tester.pumpAndSettle();
    double rowHeight(String text) => tester
        .getRect(
          find.ancestor(
            of: find.text(text),
            matching: find.byType(OverflowBox),
          ),
        )
        .height;
    final shortRow = rowHeight('Item 0');

    await tester.scrollUntilVisible(
      find.text('Subtitle 300'),
      200,
      maxScrolls: 500,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await tester.pumpAndSettle();

    for (final index in [300, 301]) {
      final subtitle = find.text('Subtitle $index');
      final tile = find.ancestor(of: subtitle, matching: find.byType(ListTile));
      expect(rowHeight('Item $index'), greaterThan(shortRow));
      expect(
        tester.getRect(tile).height,
        lessThanOrEqualTo(rowHeight('Item $index')),
      );
    }
  });

  testWidgets('measures the rows, when the list is shown after being covered', (
    tester,
  ) async {
    await show(
      tester,
      (offset, take) async => ModelList([], offset, count),
      covered: true,
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(Shimmer), findsWidgets);
  });

  testWidgets('taller rows after a reload do not overflow', (tester) async {
    var offsetOfIndices = 0;
    await show(
      tester,
      (offset, take) async => ModelList(
        [
          for (var i = offset; i < (offset + take).clamp(0, count); i++)
            _Item(i + offsetOfIndices),
        ],
        offset,
        count,
      ),
    );
    await tester.pumpAndSettle();

    offsetOfIndices = 1000;
    await tester.tap(find.byIcon(Symbols.refresh));
    for (var i = 0; i < 5; i++) {
      await tester.pump();
      expect(tester.takeException(), isNull);
    }

    expect(find.text('Subtitle 1000'), findsOneWidget);
  });

  testWidgets(
    'a click and closing its form clear the row chosen with the arrow keys',
    (tester) async {
      await show(tester, (offset, take) async => window(offset, take));
      await tester.pump();
      await tester.pump();
      await tester.pump();

      Color? tint(int index) => tester
          .widget<ListTile>(
            find.ancestor(
              of: find.text('Item $index'),
              matching: find.byType(ListTile),
            ),
          )
          .tileColor;

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(tint(0), isNotNull);

      await tester.tap(find.text('Item 2'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tint(0), isNull);
      expect(tint(2), isNull);
    },
  );

  testWidgets('escape clears the row chosen with the arrow keys', (
    tester,
  ) async {
    await show(tester, (offset, take) async => window(offset, take));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    Color? tint(int index) => tester
        .widget<ListTile>(
          find.ancestor(
            of: find.text('Item $index'),
            matching: find.byType(ListTile),
          ),
        )
        .tileColor;

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(tint(0), isNotNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(tint(0), isNull);
  });
}
