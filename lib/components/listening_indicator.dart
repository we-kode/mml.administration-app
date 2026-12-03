import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Small animated equalizer, which shows that a client is listening. Shows
/// still bars, if animations are turned off in the system.
class ListeningIndicator extends StatefulWidget {
  /// Color of the bars.
  final Color color;

  /// Height of the indicator.
  final double size;

  /// Initializes the indicator.
  const ListeningIndicator({super.key, required this.color, this.size = 14});

  @override
  State<ListeningIndicator> createState() => _ListeningIndicatorState();
}

class _ListeningIndicatorState extends State<ListeningIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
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
  Widget build(BuildContext context) {
    var size = widget.size;
    return SizedBox(
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var bar = 0; bar < 3; bar++)
              Container(
                width: size / 4,
                height:
                    size *
                    (0.35 +
                        0.65 *
                            (0.5 +
                                0.5 *
                                    sin(
                                      2 * pi * (_controller.value + bar / 3),
                                    ))),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(size / 8),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
