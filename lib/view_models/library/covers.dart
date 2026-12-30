import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/services/library/covers.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// Covers of a grid, which are loaded in chunks and filtered.
class CoversViewModel extends ChangeNotifier with DisposableNotifier {
  final CoverService _service;
  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether covers can be added.
  bool get canCreate => _permissions.can([Permissions.coversCreate]);

  /// Whether covers can be deleted.
  bool get canDelete => _permissions.can([Permissions.coversDelete]);

  /// Number of covers loaded at once.
  static const int pageSize = 60;

  /// The loaded covers.
  List<Cover> covers = [];

  /// Number of all covers matching the filters or null, until it is known.
  int? total;

  /// Whether covers are being loaded.
  bool loading = false;

  /// Whether the last load failed.
  bool failed = false;

  /// Controller of the search.
  final TextEditingController search = TextEditingController();

  /// Ids of the selected covers.
  final Set<String> selected = {};

  /// Whether covers are being selected.
  bool selecting = false;

  bool _unassigned = false;
  Timer? _searchTimer;
  int _request = 0;

  /// Initializes the view model with the [service] to use.
  CoversViewModel({CoverService? service})
    : _service = service ?? CoverService.getInstance();

  @override
  void dispose() {
    _searchTimer?.cancel();
    search.dispose();
    super.dispose();
  }

  /// Whether only unused covers are shown.
  bool get unassigned => _unassigned;

  set unassigned(bool value) {
    _unassigned = value;
    reload();
  }

  /// Whether further covers can be loaded.
  bool get hasMore => total == null || covers.length < total!;

  /// Loads the covers matching the search shortly after the last key press.
  void onSearch(String _) {
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDelay, reload);
  }

  /// Loads the covers again. The shown covers stay until then.
  Future<void> reload() => _load(0);

  /// Loads the next covers, unless covers are being loaded.
  Future<void> loadMore() async {
    if (!loading && !failed && hasMore) {
      await _load(covers.length);
    }
  }

  Future<void> _load(int offset) async {
    var request = ++_request;
    loading = true;
    failed = false;
    notifyListeners();
    try {
      var text = search.text.trim();
      var (items, count) = await _service.list(
        filter: text.isEmpty ? null : text,
        offset: offset,
        take: offset == 0 && covers.length > pageSize
            ? covers.length
            : pageSize,
        unassigned: _unassigned,
      );
      if (request != _request) {
        return;
      }

      var known = {
        if (offset > 0)
          for (var cover in covers) cover.coverId,
      };
      covers = [
        if (offset > 0) ...covers,
        for (var cover in items)
          if (!known.contains(cover.coverId)) cover,
      ];
      // Covers deleted meanwhile leave fewer than counted.
      total = items.isEmpty ? covers.length : count;
      selected.retainAll([for (var cover in covers) cover.coverId]);
    } catch (_) {
      // Errors are shown by the api service.
      if (request != _request) {
        return;
      }
      failed = true;
    }
    loading = false;
    notifyListeners();
  }

  /// Starts or ends selecting covers.
  void setSelecting(bool value) {
    selecting = value;
    selected.clear();
    notifyListeners();
  }

  /// Selects or deselects the [cover].
  void toggle(Cover cover) {
    selecting = true;
    if (!selected.remove(cover.coverId)) {
      selected.add(cover.coverId!);
    }
    notifyListeners();
  }

  /// The selected covers.
  List<Cover> get selection => [
    for (var cover in covers)
      if (selected.contains(cover.coverId)) cover,
  ];

  /// Selects all loaded covers.
  void selectLoaded() {
    selected.addAll([for (var cover in covers) cover.coverId!]);
    notifyListeners();
  }
}

/// Time without typing, after which the covers are searched.
const Duration _searchDelay = Duration(milliseconds: 300);
