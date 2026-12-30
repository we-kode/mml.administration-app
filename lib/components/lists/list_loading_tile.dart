import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:shimmer/shimmer.dart';

/// Row of an item of a list, which is not loaded yet.
class ListLoadingTile extends StatelessWidget {
  /// Initializes the row.
  const ListLoadingTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      highlightColor: Theme.of(context).colorScheme.surface,
      child: ListTile(
        title: Stack(
          children: [
            Container(
              width: WkdSpace.s4 * 12.5,
              height: WkdSpace.s4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurface,
                borderRadius: BorderRadius.circular(WkdShape.extraSmall),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
