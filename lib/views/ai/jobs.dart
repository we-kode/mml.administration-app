import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/async_list_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/models/subfilter.dart';
import 'package:mml_admin/view_models/ai/jobs.dart';
import 'package:mml_admin/views/ai/failed_filter_chip.dart';
import 'package:mml_admin/views/ai/section_chips.dart';
import 'package:mml_admin/views/ai/section_subfilter.dart';
import 'package:provider/provider.dart';

/// Live updated list of the pending, running and failed AI jobs.
class AiJobsView extends StatelessWidget {
  /// The chips to switch between the sections of the AI page.
  final AiSectionChips sectionChips;

  /// Initializes the view.
  const AiJobsView({super.key, required this.sectionChips});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AiJobsViewModel>(
      create: (context) => AiJobsViewModel(),
      builder: (context, _) {
        var vm = Provider.of<AiJobsViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return AsyncListView(
          subfilter: AiSectionSubfilterView(
            chips: sectionChips,
            filter: vm.filter,
            tags: [AiFailedFilterChip(filter: vm.filter)],
          ),
          refresh: vm.refresh,
          showAddButton: false,
          actions: [
            if (vm.canReprocess)
              IconButton(
                onPressed: () => vm.backfill(locales),
                icon: const Icon(Symbols.playlist_add),
                tooltip: locales.aiBackfill,
              ),
          ],
          loadData: vm.load,
          deleteItems: <T>(List<T> items) async => false,
          editItem: (ModelBase item, Subfilter? subfilter) async => false,
        );
      },
    );
  }
}
