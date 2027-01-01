import 'package:material_ui/material_ui.dart';

/// Places the [sections] in as many columns of at least [minWidth] as fit into
/// the [width], each into the column with the smallest estimated height so far,
/// so columns of different heights do not leave gaps.
class Masonry extends StatelessWidget {
  /// Available width.
  final double width;

  /// Smallest width of a column.
  final double minWidth;

  /// Space between the columns and sections.
  final double gap;

  /// The sections with their weights, which estimate their heights.
  final List<(Widget, double)> sections;

  /// Initializes the columns.
  const Masonry({
    super.key,
    required this.width,
    required this.minWidth,
    required this.gap,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    var count = ((width + gap) / (minWidth + gap)).floor().clamp(1, 99);
    var columns = [for (var i = 0; i < count; i++) <Widget>[]];
    var heights = List.filled(count, 0.0);
    for (var (section, weight) in sections) {
      var column = heights.indexOf(heights.reduce((a, b) => a < b ? a : b));
      columns[column].add(section);
      heights[column] += weight;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: gap,
      children: [
        for (var column in columns)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: column,
            ),
          ),
      ],
    );
  }
}
