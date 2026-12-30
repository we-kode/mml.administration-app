import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/groups/edit.dart';
import 'package:mml_admin/views/groups/edit.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('switches the default group without a frame like other forms', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(body: GroupEditDialog(groupId: null)),
      ),
    );
    await tester.pumpAndSettle();

    var tile = find.byType(WkdSwitchTile);
    var vm = tester.element(tile).read<GroupEditDialogViewModel>();
    expect(
      find.ancestor(of: tile, matching: find.byType(InputDecorator)),
      findsNothing,
    );

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(vm.group.isDefault, isTrue);
    expect(tester.widget<WkdSwitchTile>(tile).value, isTrue);

    vm.errors = {
      vm.isDefaultField: ['Not allowed'],
    };
    vm.formKey.currentState!.validate();
    await tester.pumpAndSettle();
    expect(find.text('Not allowed'), findsOneWidget);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.text('Not allowed'), findsNothing);
    expect(vm.group.isDefault, isFalse);
  });
}
