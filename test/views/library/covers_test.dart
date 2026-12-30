import 'dart:convert';

import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/library/cover_tile.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/manager/image_cache_manager.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/services/ai/ai_suggestion_exception.dart';
import 'package:mml_admin/services/library/covers.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/theme/wkd_theme.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/library/cover_actions.dart';
import 'package:mml_admin/view_models/library/cover_edit.dart';
import 'package:mml_admin/view_models/library/covers.dart';
import 'package:mml_admin/views/library/cover_design_dialog.dart';
import 'package:mml_admin/views/library/cover_edit.dart';
import 'package:mml_admin/views/library/covers.dart';

import '../../util/fake_api.dart';

Widget _app(Widget child) => MaterialApp(
  theme: wkdTheme(lightColorScheme, lightStatusColors),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('en'),
  home: Scaffold(body: child),
);

Map<String, Object?> _cover(int id, {bool used = false}) => {
  'coverId': '$id',
  'fileName': '$id.jpg',
  'name': 'Cover $id',
  'records': used ? 2 : 0,
  'isDeletable': !used,
};

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));
  late FakeApi api;

  setUp(() {
    api = FakeApi();
    PermissionService.getInstance().permissions.value = AdminPermissions.all;
  });

  group('view model', () {
    CoversViewModel create() {
      var vm = CoversViewModel(service: CoverService.withApi(api));
      addTearDown(vm.dispose);
      return vm;
    }

    test('loads further covers without duplicates', () async {
      api.answers['/media/cover'] = (
        200,
        {
          'items': [_cover(1), _cover(2)],
          'totalCount': 3,
        },
      );
      var vm = create();
      await vm.reload();
      expect(vm.hasMore, isTrue);

      api.answers['/media/cover'] = (
        200,
        {
          'items': [_cover(2), _cover(3)],
          'totalCount': 3,
        },
      );
      await vm.loadMore();

      expect(vm.covers.map((c) => c.coverId), ['1', '2', '3']);
      expect(vm.hasMore, isFalse);
      expect(api.requests.last.query!['skip'], 2);
    });

    test('selects used and unused covers', () async {
      api.answers['/media/cover'] = (
        200,
        {
          'items': [_cover(1, used: true), _cover(2)],
          'totalCount': 2,
        },
      );
      var vm = create();
      await vm.reload();

      vm.toggle(vm.covers.first);
      expect(vm.selection.single.isDeletable, isFalse);
      vm.selectLoaded();
      expect(vm.selected, {'1', '2'});
    });

    test('keeps failed loads visible', () async {
      api.answers['/media/cover'] = (500, null);
      var vm = create();
      await vm.reload();

      expect(vm.failed, isTrue);
      expect(vm.loading, isFalse);
    });
  });

  testWidgets('used covers name why they cannot be deleted', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    var folder = Directory.systemTemp.createTempSync('mml_admin_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => folder.path,
    );
    await tester.runAsync(ImageCacheManager.init);
    api.answers['/media/cover'] = (
      200,
      {
        'items': [_cover(1, used: true), _cover(2)],
        'totalCount': 2,
      },
    );
    await tester.pumpWidget(
      _app(
        CoversView(
          createViewModel: () =>
              CoversViewModel(service: CoverService.withApi(api)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(CoverTile), findsNWidgets(2));
    expect(find.text(locales.usageRecords(2)), findsOneWidget);
    expect(find.text(locales.unassigned), findsNWidgets(2));

    await tester.tap(find.text('Cover 1'), buttons: kSecondaryButton);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text(locales.stillUsed(locales.usageRecords(2))),
      findsOneWidget,
    );
    expect(
      tester
          .widget<PopupMenuItem<VoidCallback>>(
            find.ancestor(
              of: find.text(locales.remove),
              matching: find.byType(PopupMenuItem<VoidCallback>),
            ),
          )
          .enabled,
      isFalse,
    );

    await tester.tap(find.text(locales.select));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    var delete = find.widgetWithIcon(IconButton, Symbols.delete);
    expect(tester.widget<IconButton>(delete).onPressed, isNull);
    expect(
      tester.widget<IconButton>(delete).tooltip,
      locales.stillUsed(locales.usageRecords(2)),
    );
    await tester.tap(find.text('Cover 1'));
    await tester.tap(find.text('Cover 2'));
    await tester.pump();
    expect(tester.widget<IconButton>(delete).onPressed, isNotNull);
  });

  test('downloads are named by the cover and the type of the image', () {
    String name(Cover cover, List<int> content) =>
        CoverActions.fileName(locales, cover, Uint8List.fromList(content));

    expect(name(Cover(name: 'Chor: 1/2'), [0x89, 0x50]), 'Chor_1_2.png');
    expect(name(Cover(description: 'Лето'), [0xFF, 0xD8]), 'Лето.jpg');
    expect(name(Cover(name: 'a' * 300), []).length, 104);
  });

  test('downloads keep existing files', () async {
    var folder = Directory.systemTemp.createTempSync('mml_covers');
    addTearDown(() => folder.deleteSync(recursive: true));
    for (var i = 1; i <= 3; i++) {
      await CoverActions.saveIn(
        folder.path,
        locales,
        Cover(name: 'Choir'),
        Uint8List.fromList([i]),
      );
    }

    expect(
      [
        for (var name in ['Choir', 'Choir (2)', 'Choir (3)'])
          File('${folder.path}/$name.jpg').readAsBytesSync().single,
      ],
      [1, 2, 3],
    );
  });

  testWidgets('admins without edit right can only download', (tester) async {
    PermissionService.getInstance().permissions.value = const AdminPermissions(
      permissions: [Permissions.coversView],
    );
    api.answers['/media/cover/1'] = (200, _cover(1));
    await tester.pumpWidget(
      _app(
        CoverEditDialog(
          id: '1',
          viewModel: CoverEditViewModel(
            '1',
            service: CoverService.withApi(api),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byType(ActionChip));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(locales.download), findsOneWidget);
    expect(find.text(locales.uploadImage), findsNothing);
  });

  group('design', () {
    testWidgets('is previewed and applied', (tester) async {
      var image = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
      );
      Object? result;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await showDialog(
                context: context,
                builder: (context) =>
                    CoverDesignDialog(design: (_) async => image),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, locales.coverAiApply),
            )
            .onPressed,
        isNull,
      );
      await tester.enterText(find.byType(TextField), 'Summer');
      await tester.pump();
      await tester.tap(find.text(locales.coverAiCreate));
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, locales.coverAiApply));
      await tester.pumpAndSettle();
      expect(result, same(image));
    });

    testWidgets('shows the error of the image API', (tester) async {
      await tester.pumpWidget(
        _app(
          CoverDesignDialog(
            design: (_) async => throw AiSuggestionException('Timeout'),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'Summer');
      await tester.pump();
      await tester.tap(find.text(locales.coverAiCreate));
      await tester.pumpAndSettle();

      expect(find.text(locales.aiSuggestionFailed('Timeout')), findsOneWidget);
    });
  });
}
