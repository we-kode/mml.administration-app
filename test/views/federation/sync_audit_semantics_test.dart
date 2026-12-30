import '../../view_models/federation/sync_audit_test.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/federation/audit.dart';
import 'package:mml_admin/views/federation/audit_table.dart';

import '../../util/semantics_recorder.dart';

void main() {
  final binding = SemanticsRecordingBinding();
  final locales = lookupAppLocalizations(const Locale('en'));

  testWidgets('hovering the tooltips of a row keeps all nodes in the tree', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final vm = AuditViewModel(ValueNotifier(0), service: FakeAuditService(5));
    await vm.init();
    await tester.binding.setSurfaceSize(const Size(1600, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: ListenableBuilder(
            listenable: vm,
            builder: (context, _) => AuditTable(vm: vm),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    for (final tooltip in [locales.auditSuccess, locales.auditOutgoing]) {
      await mouse.moveTo(tester.getCenter(find.byTooltip(tooltip).first));
      await tester.pump(const Duration(seconds: 2));
    }
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();

    expect(binding.orphans, isEmpty);
    semantics.dispose();
  });
}
