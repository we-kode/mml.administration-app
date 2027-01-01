import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/area_form.dart';
import 'package:mml_admin/components/library/reference_list.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/views/records/edit.dart';

/// List of records, which open in their form next to
/// the list of records.
class RecordReferences extends StatelessWidget {
  /// Loads a part of the records.
  final Future<ModelList> Function(int offset, int take) load;

  /// Initializes the list.
  const RecordReferences({super.key, required this.load});

  @override
  Widget build(BuildContext context) => ReferenceList(
    load: load,
    onOpen: (item) => showAreaForm(
      context: context,
      route: RecordsViewModel.route,
      itemId: item.getIdentifier(),
      builder: (context) =>
          RecordEditDialog(recordId: (item as Record).recordId),
    ),
  );
}
