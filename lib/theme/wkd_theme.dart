import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_status_colors.dart';
import 'package:mml_admin/theme/wkd_size.dart';

/// Returns the theme of the WeKoDe design system for the [scheme] with the
/// [status] colors: M3 components in the compact density of desktop apps.
ThemeData wkdTheme(ColorScheme scheme, WkdStatusColors status) {
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  final text = base.textTheme;
  const extraSmall = BorderRadius.all(Radius.circular(WkdShape.extraSmall));

  // Buttons are pills at rest and morph to the medium corner when pressed.
  final buttonShape = WidgetStateProperty.resolveWith<OutlinedBorder>(
    (states) => states.contains(WidgetState.pressed)
        ? const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(WkdShape.medium)),
          )
        : const StadiumBorder(),
  );
  final buttonStyle = ButtonStyle(
    shape: buttonShape,
    minimumSize: const WidgetStatePropertyAll(Size(WkdSpace.s12, _control)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: WkdSpace.s4),
    ),
    textStyle: WidgetStatePropertyAll(text.labelLarge),
  );

  final inputDecoration = InputDecorationTheme(
    isDense: true,
    filled: true,
    fillColor: scheme.surfaceContainerLowest,
    border: const OutlineInputBorder(borderRadius: extraSmall),
    enabledBorder: OutlineInputBorder(
      borderRadius: extraSmall,
      borderSide: BorderSide(color: scheme.outline),
    ),
    helperMaxLines: 4,
    errorMaxLines: 5,
    // Icons in a field, e.g. the arrow of a dropdown, keep its height.
    prefixIconConstraints: const BoxConstraints(
      minWidth: _control,
      minHeight: _control,
    ),
    suffixIconConstraints: const BoxConstraints(
      minWidth: _control,
      minHeight: _control,
    ),
  );

  return base.copyWith(
    visualDensity: VisualDensity.compact,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    extensions: [status],
    iconTheme: IconThemeData(
      color: scheme.onSurfaceVariant,
      size: WkdSpace.s6,
      fill: 0,
      weight: 400,
      grade: 0,
      opticalSize: WkdSpace.s6,
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
      space: 1,
      thickness: 1,
    ),
    inputDecorationTheme: inputDecoration,
    // Dropdown menus do not take the input decoration of the theme. A
    // collapsed decoration removes the padding around their arrow, so they
    // are as high as the other fields and the arrow stays centered. An even
    // leading centers the text next to the arrow with every font.
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: text.bodyLarge?.copyWith(
        leadingDistribution: TextLeadingDistribution.even,
      ),
      inputDecorationTheme: inputDecoration.copyWith(
        isCollapsed: true,
        contentPadding: const EdgeInsets.fromLTRB(
          WkdSpace.s3,
          WkdSpace.s2,
          0,
          WkdSpace.s2,
        ),
        suffixIconConstraints: const BoxConstraints.tightFor(
          width: _control,
          height: _control,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
    outlinedButtonTheme: OutlinedButtonThemeData(style: buttonStyle),
    textButtonTheme: TextButtonThemeData(style: buttonStyle),
    elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle),
    segmentedButtonTheme: const SegmentedButtonThemeData(
      style: ButtonStyle(visualDensity: VisualDensity.compact),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: scheme.onSurfaceVariant,
      selectedColor: scheme.onSecondaryContainer,
      selectedTileColor: scheme.secondaryContainer,
      contentPadding: const EdgeInsets.symmetric(horizontal: WkdSpace.s4),
      minVerticalPadding: WkdSpace.s2,
      horizontalTitleGap: WkdSpace.s3,
    ),
    chipTheme: ChipThemeData(
      shape: const RoundedRectangleBorder(borderRadius: extraSmall),
      side: BorderSide(color: scheme.outline),
      labelStyle: text.labelMedium,
      padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s1),
      labelPadding: const EdgeInsets.symmetric(horizontal: WkdSpace.s1),
      // All chips show their icons like the other inactive icons.
      iconTheme: IconThemeData(
        size: WkdSpace.s4,
        color: scheme.onSurfaceVariant,
      ),
      selectedColor: scheme.secondaryContainer,
      secondarySelectedColor: scheme.secondaryContainer,
      showCheckmark: false,
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainer),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: extraSmall),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: WkdSpace.s2),
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: scheme.surfaceContainer,
      shape: const RoundedRectangleBorder(borderRadius: extraSmall),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      indicatorColor: scheme.secondaryContainer,
      selectedIconTheme: IconThemeData(
        color: scheme.onSecondaryContainer,
        fill: 1,
      ),
      unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      selectedLabelTextStyle: text.labelMedium?.copyWith(
        color: scheme.onSurface,
      ),
      unselectedLabelTextStyle: text.labelMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      labelType: NavigationRailLabelType.all,
    ),
    navigationDrawerTheme: NavigationDrawerThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      indicatorColor: scheme.secondaryContainer,
      indicatorShape: const StadiumBorder(),
      tileHeight: WkdSpace.s4 * 2.75,
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: WkdSpace.s6 * 0.8,
          fill: states.contains(WidgetState.selected) ? 1 : 0,
          color: states.contains(WidgetState.selected)
              ? scheme.onSecondaryContainer
              : scheme.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => text.labelLarge?.copyWith(
          color: states.contains(WidgetState.selected)
              ? scheme.onSecondaryContainer
              : scheme.onSurfaceVariant,
        ),
      ),
    ),
    // Search bars, fields and chips share the corner of the fields.
    searchBarTheme: SearchBarThemeData(
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: extraSmall),
      ),
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
      constraints: const BoxConstraints(minHeight: _control),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: WkdSpace.s4),
      ),
      hintStyle: WidgetStatePropertyAll(
        text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      textStyle: WidgetStatePropertyAll(text.bodyMedium),
    ),
    tabBarTheme: TabBarThemeData(
      dividerColor: scheme.outlineVariant,
      tabAlignment: TabAlignment.start,
      labelStyle: text.titleSmall,
      unselectedLabelStyle: text.titleSmall,
    ),
    dataTableTheme: DataTableThemeData(
      headingRowColor: WidgetStatePropertyAll(scheme.surfaceContainer),
      headingTextStyle: text.labelLarge?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      dataRowMinHeight: WkdSpace.s4 * 3.25,
      dataRowMaxHeight: WkdSpace.s4 * 4,
      dividerThickness: 1,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainer,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(WkdShape.medium)),
      ),
    ),
    // Dialogs lie on the high surface like in Material 3.
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(WkdShape.extraLarge)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      showCloseIcon: true,
      width: _snackBarWidth,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: TextStyle(color: scheme.onInverseSurface),
      actionTextColor: scheme.inversePrimary,
      closeIconColor: scheme.onInverseSurface,
      shape: const RoundedRectangleBorder(borderRadius: extraSmall),
    ),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 500),
    ),
  );
}

/// Width of snack bars (30rem), within the range of Material 3.
const double _snackBarWidth = WkdSpace.s4 * 30;

/// Height of buttons and single line controls in the compact density
/// (2.5rem).
const double _control = WkdSize.control;
