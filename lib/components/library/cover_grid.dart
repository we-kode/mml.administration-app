import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/library/cover_tile.dart';
import 'package:mml_admin/components/lists/list_message.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/library/covers.dart';

/// Grid of the covers of the [viewModel], which loads further covers while
/// scrolling.
class CoverGrid extends StatelessWidget {
  /// The shown covers.
  final CoversViewModel viewModel;

  /// Id of the cover, whose form is open.
  final Object? openId;

  /// Called with the clicked cover.
  final ValueChanged<Cover> onTap;

  /// Called with the cover and the global position of a secondary click.
  final void Function(Cover cover, Offset position)? onContextMenu;

  /// Called with the cover of a long press.
  final ValueChanged<Cover>? onLongPress;

  /// Initializes the grid.
  const CoverGrid({
    super.key,
    required this.viewModel,
    required this.onTap,
    this.openId,
    this.onContextMenu,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) {
      var covers = viewModel.covers;
      if (covers.isEmpty) {
        return viewModel.loading ||
                (viewModel.total == null && !viewModel.failed)
            ? const Center(child: CircularProgressIndicator())
            : ListMessage(
                failed: viewModel.failed,
                onReload: viewModel.failed ? viewModel.reload : null,
              );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          var available = constraints.maxWidth - WkdSpace.s4 * 2;
          var columns = ((available + WkdSpace.s4) / (_tileWidth + WkdSpace.s4))
              .floor()
              .clamp(1, 100);
          // The covers keep their size, when a form opens next to them.
          var width = min(_tileWidth, available);
          var rest = available - columns * width - (columns - 1) * WkdSpace.s4;
          return GridView.builder(
            padding: EdgeInsets.fromLTRB(
              WkdSpace.s4,
              WkdSpace.s4,
              WkdSpace.s4 + rest,
              WkdSpace.s4,
            ),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: WkdSpace.s4,
              crossAxisSpacing: WkdSpace.s4,
              mainAxisExtent: width + CoverTile.textHeight(context),
            ),
            itemCount: covers.length + (viewModel.hasMore ? 1 : 0),
            itemBuilder: (context, index) =>
                index < covers.length ? _tile(covers[index]) : _end(),
          );
        },
      );
    },
  );

  Widget _tile(Cover cover) => CoverTile(
    key: ValueKey(cover.coverId),
    cover: cover,
    selected:
        viewModel.selected.contains(cover.coverId) || cover.coverId == openId,
    selecting: viewModel.selecting,
    onTap: () => onTap(cover),
    onContextMenu: onContextMenu == null
        ? null
        : (position) => onContextMenu!(cover, position),
    onLongPress: onLongPress == null ? null : () => onLongPress!(cover),
  );

  /// Creates the end of the loaded covers, which loads the next ones as soon
  /// as it is built.
  Widget _end() {
    if (viewModel.failed) {
      return ListMessage(failed: true, onReload: viewModel.reload);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => viewModel.loadMore());
    return const Center(child: CircularProgressIndicator());
  }
}

/// Width of a tile.
const double _tileWidth = WkdSize.control * 4;
