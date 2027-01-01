import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Switch in the compact size used in all lists and forms.
class WkdSwitch extends StatelessWidget {
  /// Whether the switch is on.
  final bool value;

  /// Called with the new value or null, if the switch is disabled.
  final ValueChanged<bool>? onChanged;

  /// Initializes the switch.
  const WkdSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: FittedBox(
        child: Switch(value: value, onChanged: onChanged),
      ),
    );
  }
}

/// Height of the switch (1.5rem).
const double _height = WkdSpace.s6;
