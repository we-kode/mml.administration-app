import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/list_message.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';

/// List of the items, e.g. records or rules, which use an entry of the
/// catalog. Further items are loaded with a button.
class ReferenceList extends StatefulWidget {
  /// Loads [take] items starting at [offset].
  final Future<ModelList> Function(int offset, int take) load;

  /// Opens an item, null shows the items only.
  final void Function(ModelBase item)? onOpen;

  /// Initializes the list.
  const ReferenceList({super.key, required this.load, this.onOpen});

  @override
  State<ReferenceList> createState() => _ReferenceListState();
}

class _ReferenceListState extends State<ReferenceList> {
  final List<ModelBase> _items = [];
  int _total = 0;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      var chunk = await widget.load(_items.length, _take);
      _items.addAll(chunk.whereType<ModelBase>());
      _total = chunk.totalCount;
    } catch (_) {
      // Errors are shown by the api service.
      _failed = true;
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_failed || (_items.isEmpty && !_loading)) {
      return ListMessage(failed: _failed, onReload: _failed ? _load : null);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var (index, item) in _items.indexed) ...[
          if (index > 0) const Divider(height: 1),
          _row(context, item),
        ],
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_items.length < _total)
          TextButton(
            onPressed: _load,
            child: Text(AppLocalizations.of(context)!.loadMore),
          ),
      ],
    );
  }

  Widget _row(BuildContext context, ModelBase item) {
    var title = item.getDisplayDescription();
    var subtitle = item.getSubtitle(context) ?? '';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Tooltip(
        message: title,
        child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      subtitle: subtitle.isEmpty
          ? null
          : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: widget.onOpen == null ? null : () => widget.onOpen!(item),
    );
  }
}

/// Number of items loaded at once.
const int _take = 50;
