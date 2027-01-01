import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/filter/wkd_search_bar.dart';
import 'package:mml_admin/components/library/cover_grid.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/library/covers.dart';

/// Dialog to choose a cover of the cover library. It is closed with the
/// clicked cover.
class SelectCoverDialog extends StatefulWidget {
  /// Creates the view model; tests pass their own.
  final CoversViewModel Function()? createViewModel;

  /// Initializes the dialog.
  const SelectCoverDialog({super.key, this.createViewModel});

  @override
  State<SelectCoverDialog> createState() => _SelectCoverDialogState();
}

class _SelectCoverDialogState extends State<SelectCoverDialog> {
  late final CoversViewModel _vm =
      (widget.createViewModel?.call() ?? CoversViewModel())..reload();

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(locales.selectCover),
      content: SizedBox(
        width: WkdSize.pane,
        height: WkdSize.dialog,
        child: Column(
          spacing: WkdSpace.s2,
          children: [
            WkdSearchBar(controller: _vm.search, onChanged: _vm.onSearch),
            Expanded(
              child: CoverGrid(
                viewModel: _vm,
                onTap: (cover) => Navigator.pop(context, cover),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(locales.cancel),
        ),
      ],
    );
  }
}
