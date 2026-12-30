import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/library/library_section.dart';

/// View model of the catalog with the genres, artists, albums and covers of
/// the records.
class LibraryViewModel extends ChangeNotifier {
  /// Route of the catalog.
  static const String route = '/library';

  /// The section chosen in the navigation. It is kept between visits of the
  /// page.
  static final ValueNotifier<LibrarySection> selectedSection = ValueNotifier(
    LibrarySection.genres,
  );

  /// Initializes the view model and shows the first section the admin may
  /// see, if the chosen one is not allowed.
  LibraryViewModel() {
    var allowed = allowedSections;
    if (allowed.isNotEmpty && !allowed.contains(selectedSection.value)) {
      selectedSection.value = allowed.first;
    }
  }

  /// The sections the admin may see.
  static List<LibrarySection> get allowedSections => [
    for (var section in LibrarySection.values)
      if (PermissionService.getInstance().can([section.view])) section,
  ];
}
