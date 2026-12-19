import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/async_list_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/models/subfilter.dart';
import 'package:mml_admin/view_models/ai/genre_item.dart';
import 'package:mml_admin/view_models/ai/genres.dart';
import 'package:mml_admin/views/ai/section_chips.dart';
import 'package:mml_admin/views/ai/section_subfilter.dart';
import 'package:provider/provider.dart';

/// List of the genres with a switch, which activates the transcription. The
/// preparation of a genre is edited by tapping it.
class AiGenresView extends StatelessWidget {
  /// The chips to switch between the sections of the AI page.
  final AiSectionChips sectionChips;

  /// Initializes the view.
  const AiGenresView({super.key, required this.sectionChips});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AiGenresViewModel>(
      create: (context) => AiGenresViewModel(),
      builder: (context, _) {
        var vm = Provider.of<AiGenresViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return AsyncListView(
          subfilter: AiSectionSubfilterView(chips: sectionChips),
          refresh: vm.refresh,
          showAddButton: false,
          loadData: ({filter, offset, take, subfilter}) =>
              vm.load(locales, filter: filter, offset: offset, take: take),
          deleteItems: <T>(List<T> items) async => false,
          editItem: !vm.canEdit
              ? null
              : (ModelBase item, Subfilter? subfilter) =>
                    vm.edit(context, (item as AiGenreItem).setting),
        );
      },
    );
  }
}
