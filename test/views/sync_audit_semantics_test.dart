import 'dart:ui' as ui;

import '../view_models/sync_audit_test.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/sync/audit.dart';
import 'package:mml_admin/views/sync/audit.dart';

/// Semantics nodes sent to the platform, by id with their children.
final Map<int, List<int>> _tree = {};

/// Ids of sent nodes, which are not part of the tree, like the Windows
/// accessibility bridge rejects them.
final List<int> _orphans = [];

/// Records the semantics updates instead of sending them to the platform.
class _RecordingBuilder implements ui.SemanticsUpdateBuilder {
  _RecordingBuilder(this._builder);

  final ui.SemanticsUpdateBuilder _builder;
  final Map<int, List<int>> _updates = {};

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #updateNode) {
      _updates[invocation.namedArguments[#id] as int] =
          (invocation.namedArguments[#childrenInTraversalOrder] as List<int>)
              .toList();
      return null;
    }
    if (invocation.memberName != #build) {
      return null;
    }

    _tree.addAll(_updates);
    final reachable = <int>{};
    void visit(int id) {
      if (reachable.add(id)) {
        _tree[id]?.forEach(visit);
      }
    }

    visit(0);
    _orphans.addAll(_updates.keys.where((id) => !reachable.contains(id)));
    _tree.removeWhere((id, _) => !reachable.contains(id));
    return _builder.build();
  }
}

/// Test binding recording the semantics updates.
class _RecordingBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  ui.SemanticsUpdateBuilder createSemanticsUpdateBuilder() =>
      _RecordingBuilder(super.createSemanticsUpdateBuilder());
}

void main() {
  _RecordingBinding();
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

    expect(_orphans, isEmpty);
    semantics.dispose();
  });
}
