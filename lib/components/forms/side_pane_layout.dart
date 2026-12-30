import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/side_pane.dart';
import 'package:mml_admin/view_models/main/side_pane.dart';

/// Shows the [page] with the side pane of the [controller] next to it. If the
/// window gets too narrow for both while a form is open, the form stays open
/// and covers a part of the page.
class SidePaneLayout extends StatelessWidget {
  /// The pane, which holds the shown form.
  final SidePaneController controller;

  /// The page next to the pane.
  final Widget page;

  /// Initializes the layout.
  const SidePaneLayout({
    super.key,
    required this.controller,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        controller.wide =
            constraints.maxWidth >= sidePaneWidth + sidePanePageWidth;
        return ListenableBuilder(
          listenable: controller,
          builder: (context, child) => Stack(
            children: [
              Positioned.fill(
                right: controller.wide && controller.isOpen ? sidePaneWidth : 0,
                child: child!,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: SidePane(controller: controller),
              ),
            ],
          ),
          child: page,
        );
      },
    );
  }
}
