import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

/// Test binding recording the semantics updates sent to the platform. It
/// collects the ids of sent nodes, which are not part of the tree, like the
/// Windows accessibility bridge rejects them (flutter/flutter#182444).
class SemanticsRecordingBinding extends AutomatedTestWidgetsFlutterBinding {
  /// Semantics nodes sent to the platform, by id with their children.
  final Map<int, List<int>> tree = {};

  /// Ids of sent nodes, which are not part of the tree.
  final List<int> orphans = [];

  @override
  ui.SemanticsUpdateBuilder createSemanticsUpdateBuilder() =>
      _RecordingBuilder(this, super.createSemanticsUpdateBuilder());
}

class _RecordingBuilder implements ui.SemanticsUpdateBuilder {
  _RecordingBuilder(this._binding, this._builder);

  final SemanticsRecordingBinding _binding;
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

    final tree = _binding.tree..addAll(_updates);
    final reachable = <int>{};
    void visit(int id) {
      if (reachable.add(id)) {
        tree[id]?.forEach(visit);
      }
    }

    visit(0);
    _binding.orphans.addAll(
      _updates.keys.where((id) => !reachable.contains(id)),
    );
    tree.removeWhere((id, _) => !reachable.contains(id));
    return _builder.build();
  }
}
