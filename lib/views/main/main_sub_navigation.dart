import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/sub_navigation.dart';
import 'package:mml_admin/extensions/library/library_labels.dart';
import 'package:mml_admin/view_models/ai/ai.dart';
import 'package:mml_admin/view_models/federation/overview.dart';
import 'package:mml_admin/view_models/library/library.dart';
import 'package:mml_admin/view_models/main/main.dart';
import 'package:mml_admin/views/main/page_labels.dart';

/// Pages of the selected area as navigation drawer. The sections of the AI, catalog
/// and sync pages are listed as pages of their own below the name of the page.
class MainSubNavigation extends StatelessWidget {
  /// View model of the main view.
  final MainViewModel vm;

  /// Initializes the widget.
  const MainSubNavigation({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var area = vm.selectedArea;
    if (area == null) {
      return const SizedBox.shrink();
    }

    return ListenableBuilder(
      listenable: Listenable.merge([
        AiViewModel.selectedSection,
        LibraryViewModel.selectedSection,
        SyncOverviewViewModel.selectedSection,
        vm.syncUpdateAvailable,
      ]),
      builder: (context, _) {
        var children = <Widget>[
          SubNavigation.title(context, vm.locales.area(area)),
        ];
        var actions = <VoidCallback>[];
        int? selected;
        void add(
          String label,
          IconData icon,
          bool isSelected,
          VoidCallback? onTap, {
          String? disabledInfo,
        }) {
          if (isSelected) {
            selected = actions.length;
          }
          actions.add(onTap ?? () {});
          children.add(
            NavigationDrawerDestination(
              enabled: onTap != null,
              icon: Icon(icon),
              label: SubNavigation.label(label, tooltip: disabledInfo),
            ),
          );
        }

        for (var route in vm.areaPages(area)) {
          if (route == AiViewModel.route) {
            children.add(SubNavigation.title(context, vm.locales.aiNavigation));
            for (var section in AiViewModel.allowedSections) {
              var (label, icon) = vm.locales.aiSection(section);
              add(
                label,
                icon,
                vm.selectedRoute == route &&
                    AiViewModel.selectedSection.value == section,
                () => vm.select(route, section: section),
              );
            }
          } else if (route == LibraryViewModel.route) {
            children.add(SubNavigation.title(context, vm.locales.catalog));
            for (var section in LibraryViewModel.allowedSections) {
              var (label, icon) = vm.locales.librarySection(section);
              add(
                label,
                icon,
                vm.selectedRoute == route &&
                    LibraryViewModel.selectedSection.value == section,
                () => vm.select(route, section: section),
              );
            }
          } else if (route == SyncOverviewViewModel.route) {
            children.add(
              SubNavigation.title(
                context,
                vm.locales.sync,
                badge: vm.syncUpdateAvailable.value,
              ),
            );
            for (var section in SyncOverviewViewModel.allowedSections) {
              var (label, icon) = vm.locales.syncSection(section);
              add(
                label,
                icon,
                vm.selectedRoute == route &&
                    SyncOverviewViewModel.selectedSection.value == section,
                () => vm.select(route, section: section),
              );
            }
          } else {
            var (label, icon) = vm.locales.page(route);
            var enabled = vm.isEnabled(route);
            add(
              label,
              icon,
              vm.selectedRoute == route,
              enabled ? () => vm.select(route) : null,
              disabledInfo: enabled ? null : vm.locales.statisticsDisabled,
            );
          }
        }

        return SubNavigation(
          selectedIndex: selected,
          onDestinationSelected: (index) => actions[index](),
          children: children,
        );
      },
    );
  }
}
