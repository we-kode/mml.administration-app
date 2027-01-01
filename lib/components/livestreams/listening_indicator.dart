import 'dart:math';

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Small animated waveform in the shape of the graphic_eq symbol, which shows
/// that a client is listening. Shows the still symbol, if animations are
/// turned off in the system.
class ListeningIndicator extends StatefulWidget {
  /// Color of the waveform.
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
  static const _bars = [0.45, 0.8, 1.0, 0.65, 0.4];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.of(context).disableAnimations;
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
  Widget build(BuildContext context) {
    var size = widget.size;
    if (_still) {
      return Icon(Symbols.graphic_eq, size: size, color: widget.color);
    }

    var width = size / (_bars.length * 2 - 1);
    return SizedBox(
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var bar = 0; bar < _bars.length; bar++)
              Container(
                width: width,
                height:
                    size *
                    max(
                      0.2,
                      _bars[bar] *
                          (0.6 +
                              0.4 *
                                  sin(
                                    2 *
                                        pi *
                                        (_controller.value +
                                            bar / _bars.length),
                                  )),
                    ),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(width / 2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
