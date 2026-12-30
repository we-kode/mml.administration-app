import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/gen/assets.gen.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/common/navigation_area.dart';
import 'package:mml_admin/view_models/main/main.dart';
import 'package:mml_admin/views/main/page_labels.dart';

/// Rail with the main areas the admin may see.
class MainRail extends StatelessWidget {
  /// View model of the main view.
  final MainViewModel vm;

  /// Initializes the widget.
  const MainRail({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var areas = vm.areas;
    if (areas.isEmpty) {
      return const SizedBox.shrink();
    }

    var selected = vm.selectedArea;
    return NavigationRail(
      selectedIndex: selected == null ? null : areas.indexOf(selected),
      onDestinationSelected: (index) {
        if (areas[index] != selected) {
          vm.selectArea(areas[index]);
        }
      },
      leading: Padding(
        padding: const EdgeInsets.only(bottom: WkdSpace.s3),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(WkdShape.medium),
          child: Assets.images.logo.image(
            width: WkdSize.control,
            height: WkdSize.control,
          ),
        ),
      ),
      destinations: [
        for (var area in areas)
          NavigationRailDestination(
            icon: _icon(area, false),
            selectedIcon: _icon(area, true),
            label: Text(vm.locales.area(area)),
          ),
      ],
    );
  }

  /// Returns the icon of the [area], which shows a badge on the operations,
  /// while new sync entries are available.
  Widget _icon(NavigationArea area, bool selected) {
    var icon = Icon(switch (area) {
      NavigationArea.library => Symbols.library_music,
      NavigationArea.listeners => Symbols.headphones,
      NavigationArea.administration => Symbols.admin_panel_settings,
      NavigationArea.operations => Symbols.dns,
    }, fill: selected ? 1 : 0);
    if (area != NavigationArea.operations) {
      return icon;
    }

    return ValueListenableBuilder<bool>(
      valueListenable: vm.syncUpdateAvailable,
      builder: (context, available, child) =>
          Badge(isLabelVisible: available, smallSize: WkdSpace.s2, child: icon),
    );
  }
}
