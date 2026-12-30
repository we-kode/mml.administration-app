import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/types/ai/ai_section.dart';

/// View model of the AI page with the jobs, prompt templates and genre
/// settings.
class AiViewModel extends ChangeNotifier {
  /// Route of the AI page.
  static const String route = '/ai';

  /// The section chosen in the navigation. It is kept between visits of the
  /// page.
  static final ValueNotifier<AiSection> selectedSection = ValueNotifier(
    AiSection.genres,
  );

  /// Initializes the view model and shows the first section the admin may
  /// see, if the chosen one is not allowed.
  AiViewModel() {
    var allowed = allowedSections;
    if (allowed.isNotEmpty && !allowed.contains(selectedSection.value)) {
      selectedSection.value = allowed.first;
    }
  }

  /// The shown section.
  ValueNotifier<AiSection> get section => selectedSection;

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
}
