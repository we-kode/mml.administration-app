import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/main/side_pane.dart';
import 'package:mml_admin/theme/wkd_size.dart';

/// Shows the form of the [controller] at the right of the page, while one is
/// open.
class SidePane extends StatelessWidget {
  /// The pane, which holds the shown form.
  final SidePaneController controller;

  /// Initializes the pane.
  const SidePane({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        var navigator = controller.navigator;
        if (navigator == null) {
          return const SizedBox.shrink();
        }

        return SizedBox(
          width: sidePaneWidth,
          child: Row(
            children: [
              const VerticalDivider(width: 1),
              Expanded(
                child: Material(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  // Keeps the route barriers from hiding the page from screen
                  // readers.
                  child: Semantics(
                    container: true,
                    child: Navigator(
                      key: navigator,
                      onGenerateInitialRoutes: (_, _) =>
                          controller.initialRoutes(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Width of the side pane (35rem).
const double sidePaneWidth = WkdSize.pane;

/// Smallest width of the page next to the side pane (25rem).
const double sidePanePageWidth = WkdSpace.s4 * 25;
