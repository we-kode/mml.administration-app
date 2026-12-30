import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/view_models/ai/template_item.dart';
import 'package:mml_admin/view_models/ai/templates.dart';
import 'package:provider/provider.dart';

/// List of the built-in and the admin defined prompt templates.
class AiTemplatesView extends StatelessWidget {
  /// Initializes the view.
  const AiTemplatesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AiTemplatesViewModel>(
      create: (context) => AiTemplatesViewModel(),
      builder: (context, _) {
        var vm = Provider.of<AiTemplatesViewModel>(context, listen: false);

        return AsyncListView(
          loadData: vm.load,
          deleteItems: vm.canDelete
              ? <T>(List<T> items) => vm.delete(context, items)
              : null,
          showAddButton: vm.canCreate,
          addItem: () => vm.edit(context),
          editItem: !vm.canEdit
              ? null
              : (ModelBase item, Subfilter? subfilter) =>
                    vm.edit(context, (item as AiTemplateItem).template),
        );
      },
    );
  }
}
