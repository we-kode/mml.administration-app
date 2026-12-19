import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/types/permissions.dart';
import 'package:mml_admin/types/ai_section.dart';

/// View model of the AI page with the jobs, prompt templates and genre
/// settings.
class AiViewModel extends ChangeNotifier {
  /// Route of the AI page.
  static const String route = '/ai';

  /// The shown section, the genres by default.
  final ValueNotifier<AiSection> section = ValueNotifier(
    allowedSections.firstOrNull ?? AiSection.genres,
  );

  /// Permission needed to see each section.
  static const Map<AiSection, String> sectionPermissions = {
    AiSection.genres: Permissions.aiGenresView,
    AiSection.jobs: Permissions.aiJobsView,
    AiSection.templates: Permissions.aiTemplatesView,
  };

  /// The sections the admin may see.
  static List<AiSection> get allowedSections => [
    for (var section in AiSection.values)
      if (PermissionService.getInstance().can([sectionPermissions[section]!]))
        section,
  ];

  @override
  void dispose() {
    section.dispose();
    super.dispose();
  }
}
