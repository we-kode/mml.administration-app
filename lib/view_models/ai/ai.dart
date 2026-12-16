import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/types/ai_section.dart';

/// View model of the AI page with the jobs, prompt templates and genre
/// settings.
class AiViewModel extends ChangeNotifier {
  /// Route of the AI page.
  static const String route = '/ai';

  /// The shown section, the genres by default.
  final ValueNotifier<AiSection> section = ValueNotifier(AiSection.genres);

  @override
  void dispose() {
    section.dispose();
    super.dispose();
  }
}
