import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Card in the center of the screen with a form, whose fields are the
/// [children], e.g. to log in.
class FormCard extends StatelessWidget {
  /// Key of the form.
  final GlobalKey<FormState> formKey;

  /// Content of the form.
  final List<Widget> children;

  /// Initializes the card.
  const FormCard({super.key, required this.formKey, required this.children});

  /// Maximum width of the card.
  static const double _maxWidth = WkdSpace.s4 * 27.5;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(WkdSpace.s6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Card(
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(WkdShape.extraLarge),
            ),
            child: Padding(
              padding: const EdgeInsets.all(WkdSpace.s8),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
