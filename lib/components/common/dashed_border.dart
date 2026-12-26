import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Rounded dashed border around the [child], as used for drop zones.
class DashedBorder extends StatelessWidget {
  /// Content inside the border.
  final Widget child;

  /// Color of the dashes.
  final Color color;

  /// Radius of the corners.
  final double radius;

  /// Initializes the border.
  const DashedBorder({
    super.key,
    required this.child,
    required this.color,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(color, radius),
      child: child,
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  _DashedBorderPainter(this.color, this.radius);

  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke;
    var outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(_stroke / 2),
          Radius.circular(radius),
        ),
      );
    for (var metric in outline.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += _dash + _gap) {
        canvas.drawPath(metric.extractPath(start, start + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// Width of the line (0.125rem).
const double _stroke = WkdSpace.s1 / 2;

/// Length of a dash (0.5rem).
const double _dash = WkdSpace.s2;

/// Space between the dashes (0.375rem).
const double _gap = WkdSpace.s1 * 1.5;
