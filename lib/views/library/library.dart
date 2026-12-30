import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/types/library/library_section.dart';
import 'package:mml_admin/view_models/library/library.dart';
import 'package:mml_admin/views/library/covers.dart';
import 'package:mml_admin/views/library/entries.dart';
import 'package:provider/provider.dart';

/// Page of the catalog with the genres, artists, albums and covers of the
/// records.
class LibraryScreen extends StatelessWidget {
  /// Initializes the screen.
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LibraryViewModel>(
      create: (context) => LibraryViewModel(),
      lazy: false,
      child: ValueListenableBuilder<LibrarySection>(
        valueListenable: LibraryViewModel.selectedSection,
        builder: (context, section, _) => section == LibrarySection.covers
            ? const CoversView()
            : LibraryEntriesView(key: ValueKey(section), section: section),
      ),
    );
  }
}
