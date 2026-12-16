import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/horizontal_spacer.dart';
import 'package:mml_admin/components/list_subfilter_view.dart';
import 'package:mml_admin/models/ai/ai_section_filter.dart';
import 'package:mml_admin/models/subfilter.dart';
import 'package:mml_admin/views/ai/section_chips.dart';

/// Subfilter of a list of the AI page with the section chips followed by the
/// filter [tags] of the section.
class AiSectionSubfilterView extends ListSubfilterView {
  /// The chips to switch between the sections.
  final AiSectionChips chips;

  /// The filter tags of the section.
  final List<Widget> tags;

  /// Initializes the view with the section [chips] and the [filter] of the
  /// section, which the [tags] change.
  AiSectionSubfilterView({
    super.key,
    required this.chips,
    Subfilter? filter,
    this.tags = const [],
  }) : super(filter: filter ?? AiSectionFilter());

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            chips,
            for (var tag in tags) ...[horizontalSpacer, tag],
          ],
        ),
      ),
    );
  }
}
