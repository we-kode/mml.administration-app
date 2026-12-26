import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/ai/jobs.dart';
import 'package:mml_admin/views/ai/job_filter_chips.dart';
import 'package:provider/provider.dart';

/// Live updated list of the pending, running and failed AI jobs.
class AiJobsView extends StatelessWidget {
  /// Initializes the view.
  const AiJobsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AiJobsViewModel>(
      create: (context) => AiJobsViewModel(),
      builder: (context, _) {
        var vm = Provider.of<AiJobsViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return AsyncListView(
          subfilter: AiJobFilterChips(filter: vm.filter),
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
          deleteItems: null,
          editItem: null,
        );
      },
    );
  }
}
