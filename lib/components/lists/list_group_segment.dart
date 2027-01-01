import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Row in the block of a group: rounded at the start and end of the group,
/// tight between its rows.
class ListGroupSegment extends StatelessWidget {
  /// Whether the row is the first one of the group.
  final bool isFirst;

  /// Whether the row is the last one of the group.
  final bool isLast;

  /// Content of the row.
  final Widget child;

  /// Initializes the row.
  const ListGroupSegment({
    super.key,
    required this.isFirst,
    required this.isLast,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    Radius corner(bool outer) =>
        Radius.circular(outer ? WkdShape.medium : WkdShape.extraSmall);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s3),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(
          top: corner(isFirst),
          bottom: corner(isLast),
        ),
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainer,
          child: child,
        ),
      ),
    );
  }
}
