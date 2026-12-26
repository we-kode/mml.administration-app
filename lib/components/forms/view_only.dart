import 'package:material_ui/material_ui.dart';

/// Controls of a form, which change only what the form shows and no value,
/// like switching between two views. [FormPane] does not take them as a
/// change of the admin.
class ViewOnly extends StatelessWidget {
  /// The controls.
  final Widget child;

  /// Initializes the instance.
  const ViewOnly({super.key, required this.child});

  @override
  Widget build(BuildContext context) => child;
}
