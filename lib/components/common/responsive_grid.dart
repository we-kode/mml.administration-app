import 'package:material_ui/material_ui.dart';

/// Places the [children] in as many columns of at least [minWidth] as fit into
/// the [width].
class ResponsiveGrid extends StatelessWidget {
  /// Available width.
  final double width;

  /// Smallest width of a column.
  final double minWidth;

  /// Space between the columns and rows.
  final double gap;

  /// The placed widgets.
  final List<Widget> children;

  /// Initializes the grid.
  const ResponsiveGrid({
    super.key,
    required this.width,
    required this.minWidth,
    required this.gap,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    var columns = ((width + gap) / (minWidth + gap)).floor().clamp(1, 99);
    var itemWidth = (width - gap * (columns - 1)) / columns;
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (var child in children) SizedBox(width: itemWidth, child: child),
      ],
    );
  }
}
