import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/async_list_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_genre_setting.dart';
import 'package:mml_admin/models/ai/ai_job.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/view_models/ai/genre_item.dart';
import 'package:mml_admin/view_models/ai/job_item.dart';

import 'package:mml_admin/types/ai_section.dart';
import 'package:mml_admin/views/ai/section_chips.dart';
import 'package:mml_admin/views/ai/section_subfilter.dart';

import '../util/semantics_recorder.dart';

void main() {
  final binding = SemanticsRecordingBinding();
  final locales = lookupAppLocalizations(const Locale('en'));

  Future<void> show(WidgetTester tester, List<ModelBase> items) async {
    await tester.binding.setSurfaceSize(const Size(1600, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          subfilter: AiSectionSubfilterView(
            chips: AiSectionChips(section: ValueNotifier(AiSection.genres)),
          ),
          refresh: ValueNotifier(0),
          showAddButton: false,
          deleteItems: <T>(List<T> items) async => false,
          editItem: (item, subfilter) async => false,
          loadData: ({filter, offset, take, subfilter}) async =>
              ModelList(items, 0, items.length),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> hover(WidgetTester tester, String tooltip) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    for (final element in find.byTooltip(tooltip).evaluate().take(3)) {
      await mouse.moveTo(tester.getCenter(find.byWidget(element.widget)));
      await tester.pump(const Duration(seconds: 2));
    }
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    await mouse.removePointer();
  }

  setUp(() {
    binding.tree.clear();
    binding.orphans.clear();
  });

  testWidgets(
    'hovering the switches of the genres keeps all nodes in the tree',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await show(tester, [
        AiGenreItem(
          AiGenreSetting(genreName: 'Without genre'),
          const [],
          (_) {},
        ),
        for (var i = 0; i < 3; i++)
          AiGenreItem(
            AiGenreSetting(
              genreId: '$i',
              genreName: 'Genre $i',
              transcribe: i.isEven,
            ),
            const [],
            (_) {},
          ),
      ]);

      await hover(tester, locales.aiTranscribe);

      expect(binding.orphans, isEmpty);
      semantics.dispose();
    },
  );

  testWidgets('hovering the buttons of the jobs keeps all nodes in the tree', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(tester, [
      for (var i = 0; i < 3; i++)
        AiJobItem(
          AiJob(recordId: '$i', title: 'Record $i', failed: true, attempts: 2),
          onRetry: () {},
          onCancel: () {},
        ),
    ]);

    await hover(tester, locales.aiCancelJob);

    expect(binding.orphans, isEmpty);
    semantics.dispose();
  });
}
