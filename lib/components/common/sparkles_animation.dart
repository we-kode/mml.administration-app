import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Three sparkles like those of the AI icon, which twinkle one after another
/// while the AI works. They stand still, if animations are disabled.
class SparklesAnimation extends StatefulWidget {
  /// Width and height of the animation.
  final double size;

  /// Initializes the animation.
  const SparklesAnimation({super.key, required this.size});

  @override
  State<SparklesAnimation> createState() => _SparklesAnimationState();
}

class _SparklesAnimationState extends State<SparklesAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(widget.size),
      painter: _SparklesPainter(
        _controller,
        Theme.of(context).colorScheme.primary,
        _still,
      ),
    ),
  );
}

class _SparklesPainter extends CustomPainter {
  final Animation<double> progress;
  final Color color;

  /// Whether all sparkles are shown completely.
  final bool still;

  _SparklesPainter(this.progress, this.color, this.still)
    : super(repaint: progress);

  /// Center, radius and start of the twinkling of each sparkle as shares of
  /// the size and the duration.
  static const List<(Offset, double, double)> _sparkles = [
    (Offset(0.4, 0.5), 0.36, 0),
    (Offset(0.8, 0.2), 0.17, 1 / 3),
    (Offset(0.8, 0.8), 0.17, 2 / 3),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (var (center, radius, start) in _sparkles) {
      // 1 is the full sparkle, 0 the smallest one.
      var light = still
          ? 1.0
          : (1 + cos(2 * pi * (progress.value - start))) / 2;
      canvas
        ..save()
        ..translate(center.dx * size.width, center.dy * size.height)
        ..rotate((1 - light) * _turn)
        ..drawPath(
          _star(
            radius * size.shortestSide * (_smallest + (1 - _smallest) * light),
          ),
          Paint()
            ..color = color.withValues(alpha: _dimmed + (1 - _dimmed) * light),
        )
        ..restore();
    }
  }

  /// Creates a sparkle with four tips and sides curved to its center.
  static Path _star(double radius) {
    var path = Path()..moveTo(0, -radius);
    for (var tip = 1; tip <= 4; tip++) {
      var angle = tip * pi / 2 - pi / 2;
      var side = angle - pi / 4;
      path.quadraticBezierTo(
        cos(side) * radius * _waist,
        sin(side) * radius * _waist,
        cos(angle) * radius,
        sin(angle) * radius,
      );
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_SparklesPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.still != still ||
      oldDelegate.progress != progress;
}

/// Size of the smallest state of a sparkle.
const double _smallest = 0.45;

/// Opacity of the smallest state of a sparkle.
const double _dimmed = 0.35;

/// Turn of a sparkle until its smallest state.
const double _turn = pi / 8;

/// Distance of the curve between two tips from the center.
const double _waist = 0.2;
