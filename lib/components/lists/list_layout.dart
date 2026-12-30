import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:mml_admin/components/lists/list_grouping.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';

/// Position in a list: the index of the first visible row and the scrolled
/// distance into it.
typedef ScrollAnchor = (int, double);

/// Heights and positions of the rows of a list. All rows have the height of
/// the highest one, which is measured offstage, so the position of every row
/// is known without building it.
class ListLayout {
  final ListGrouping _grouping;
  final ScrollController _controller;

  /// Height of a group header.
  double? headerExtent;

  double? _rowExtent;
  double? _tagsExtent;
  bool _needsMeasure = true;
  bool _remeasure = true;
  Expando<bool> _measured = Expando();
  List<int> _measuring = [];
  List<double> _offsets = [];

  /// Initializes the layout of the rows, which the [_controller] scrolls.
  ListLayout(this._grouping, this._controller);

  /// Whether the height of the rows is known.
  bool get isMeasured => _rowExtent != null;

  /// Height of the tags of one row, which is the same for all rows.
  double? get tagsExtent => _tagsExtent;

  /// Whether loaded rows, that were not measured yet, must be measured.
  bool get needsMeasure => _needsMeasure;

  /// Indices of the rows measured in the current frame.
  List<int> get measuring => _measuring;

  /// Start of every row followed by the end of the last row.
  List<double> get offsets => _offsets;

  /// Measures all rows again, whose height may have changed. The current
  /// height is kept until then.
  void remeasure() {
    _needsMeasure = true;
    _remeasure = true;
    _tagsExtent = null;
    _measured = Expando();
  }

  /// Takes over changed items. The rows are measured again, if all items are
  /// [loading]. The height of the rows of a [local] list is known after the
  /// first load.
  void onItemsChanged({required bool loading, required bool local}) {
    _needsMeasure = !local || _rowExtent == null || _remeasure;
    if (loading) {
      _rowExtent = null;
      _tagsExtent = null;
      _remeasure = true;
      _measured = Expando();
    }
    computeOffsets();
  }

  /// Chooses the loaded rows measured in this frame, [count] at most.
  void startMeasuring(ModelList items, int count) {
    _measuring = [];
    for (var i = 0; i < items.length && _measuring.length < count; i++) {
      if (items[i] != null && _measured[items[i]!] == null) {
        _measuring.add(i);
      }
    }
  }

  /// Takes over the measured [height] of the tags.
  void setTagsExtent(double height) => _tagsExtent = height;

  /// Takes over the measured [height] of the rows. The row height only grows,
  /// unless all rows are measured again. [hasMore] tells, whether further rows
  /// have to be measured.
  void setRowExtent(double height, ModelList items, {required bool hasMore}) {
    for (final i in _measuring) {
      if (items[i] case ModelBase item) {
        _measured[item] = true;
      }
    }
    _needsMeasure = hasMore;
    _rowExtent = _remeasure || _rowExtent == null
        ? height + 1
        : max(_rowExtent!, height + 1);
    _remeasure = false;
    computeOffsets();
  }

  /// Computes the positions of all rows.
  void computeOffsets() {
    final items = _grouping.items();
    if (items == null || _rowExtent == null) {
      _offsets = [];
      return;
    }

    _offsets = List.filled(items.length + 1, 0);
    for (var index = 0; index < items.length; index++) {
      _offsets[index + 1] = _offsets[index] + _extent(index);
    }
  }

  double _extent(int index) =>
      _rowExtent! -
      1 +
      _grouping.separator(index) +
      (_grouping.hasHeader(index) ? headerExtent ?? 0 : 0);

  /// Scrolls the row at the [index] into view.
  void scrollTo(int index) {
    if (!_controller.hasClients || _offsets.length <= index + 1) {
      return;
    }

    final position = _controller.position;
    final top = _offsets[index];
    final bottom = _offsets[index + 1];
    if (top < position.pixels) {
      _controller.jumpTo(top);
    } else if (bottom > position.pixels + position.viewportDimension) {
      _controller.jumpTo(bottom - position.viewportDimension);
    }
  }

  /// Returns the shown position or null, if nothing is shown.
  ScrollAnchor? anchor() {
    if (!_controller.hasClients) {
      return null;
    }

    final pixels = _controller.position.pixels;
    for (var index = 0; index + 1 < _offsets.length; index++) {
      if (pixels < _offsets[index + 1]) {
        return (index, pixels - _offsets[index]);
      }
    }

    return null;
  }

  /// Corrects the scroll position, so that the row of the [anchor] stays in
  /// place.
  void restore(ScrollAnchor? anchor) {
    if (anchor == null || !_controller.hasClients || _offsets.isEmpty) {
      return;
    }

    final (index, within) = anchor;
    final pixels = _offsets[min(index, _offsets.length - 1)] + within;
    final position = _controller.position;
    if (pixels != position.pixels) {
      position.correctPixels(pixels);
    }
  }
}
