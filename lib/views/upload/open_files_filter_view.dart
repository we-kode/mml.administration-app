import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/filter/filter_tag_bar.dart';
import 'package:mml_admin/components/filter/filter_tag_chip.dart';
import 'package:mml_admin/components/lists/list_subfilter_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/upload/open_files_filter.dart';

/// Filter tag of the open files of a tagging session. Without it all files
/// are shown.
class OpenFilesFilterView extends ListSubfilterView {
  final OpenFilesFilter _filter;

  /// Initializes the view of the [filter].
  const OpenFilesFilterView({super.key, required OpenFilesFilter filter})
    : _filter = filter,
      super(filter: filter);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _filter,
    builder: (context, _) => FilterTagBar(
      tags: [
        FilterTagChip(
          label: AppLocalizations.of(context)!.taggingOpen,
          icon: Symbols.audio_file,
          active: _filter.active,
          onPressed: () => _filter.active = !_filter.active,
          onCleared: () => _filter.active = false,
        ),
      ],
    ),
  );
}
