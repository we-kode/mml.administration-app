import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/mouse_drag_scroll.dart';
import 'package:mml_admin/components/filter/tag_chip.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// One line of small chips of the [available] tags below an item, which marks
/// the [assigned] ones. Without available tags only the assigned are shown.
class ItemTags extends StatelessWidget {
  /// Tags, which can be assigned.
  final List<ModelBase> available;

  /// Tags of the item.
  final List<ModelBase> assigned;

  /// Called with the changed tags, when a chip is clicked. Null disables it.
  final ValueChanged<List<ModelBase>>? onChanged;

  /// Initializes the tags.
  const ItemTags({
    super.key,
    required this.available,
    required this.assigned,
    this.onChanged,
  });

  bool _isAssigned(ModelBase tag) =>
      assigned.any((other) => other.getIdentifier() == tag.getIdentifier());

  void _toggle(ModelBase tag) => onChanged!([
    for (var other in assigned)
      if (other.getIdentifier() != tag.getIdentifier()) other,
    if (!_isAssigned(tag)) tag,
  ]);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: WkdSpace.s1),
      child: SizedBox(
        height: _height,
        child: MouseDragScroll(
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (var tag in available.isEmpty ? assigned : available)
                Padding(
                  padding: const EdgeInsets.only(right: WkdSpace.s1),
                  child: TagChip(
                    text: tag.getDisplayDescription(),
                    icon: tag.tagIcon,
                    active: _isAssigned(tag),
                    onTap: onChanged == null ? null : () => _toggle(tag),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Height of the chips (1.5rem).
const double _height = WkdSpace.s6;
