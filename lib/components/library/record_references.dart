import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/area_form.dart';
import 'package:mml_admin/components/library/reference_list.dart';
import 'package:mml_admin/models/id3_tag_filter.dart';
import 'package:mml_admin/models/record.dart';
import 'package:mml_admin/services/record.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/views/records/edit.dart';

/// List of the records matching a filter, which open in their form next to
/// the list of records.
class RecordReferences extends StatelessWidget {
  /// Filter of the records.
  final ID3TagFilter? filter;

  /// Name of the file of the cover of the records.
  final String? cover;

  /// Initializes the list.
  const RecordReferences({super.key, this.filter, this.cover});

  @override
  Widget build(BuildContext context) => ReferenceList(
    load: (offset, take) => RecordService.getInstance().getRecords(
      null,
      offset,
      take,
      filter,
      cover: cover,
    ),
    onOpen: (item) => showAreaForm(
      context: context,
      route: RecordsViewModel.route,
      itemId: item.getIdentifier(),
      builder: (context) =>
          RecordEditDialog(recordId: (item as Record).recordId),
    ),
  );
}
