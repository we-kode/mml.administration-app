import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_theme.dart';

void main() {
  testWidgets(
    'text fields and dropdowns are equally high, the arrow centered',
    (tester) async {
      final theme = wkdTheme(lightColorScheme, lightStatusColors);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Row(
              children: [
                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(labelText: 'Genre'),
                  ),
                ),
                Expanded(
                  child: DropdownMenu<String>(
                    label: const Text('Language'),
                    expandedInsets: EdgeInsets.zero,
                    inputDecorationTheme:
                        theme.dropdownMenuTheme.inputDecorationTheme,
                    dropdownMenuEntries: const [
                      DropdownMenuEntry(value: 'de', label: 'de'),
                    ],
                  ),
                ),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Kind'),
                    items: const [
                      DropdownMenuItem(value: 'a', child: Text('a')),
                    ],
                    onChanged: (_) {},
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      final height = tester.getSize(find.byType(TextField).first).height;
      final menu = tester.getRect(find.byType(DropdownMenu<String>));
      final arrow = tester.getRect(
        find.descendant(
          of: find.byType(DropdownMenu<String>),
          matching: find.byType(Icon),
        ),
      );
      expect(arrow.center.dy, moreOrLessEquals(menu.center.dy, epsilon: 0.5));
      expect(tester.getSize(find.byType(DropdownMenu<String>)).height, height);
      expect(
        tester.getSize(find.byType(DropdownButtonFormField<String>)).height,
        height,
      );
    },
  );
  test('snackbars use the inverse surface and dialogs the high surface '
      'with the extra large corners of Material 3', () {
    final dark = wkdTheme(darkColorScheme, darkStatusColors);
    final light = wkdTheme(lightColorScheme, lightStatusColors);

    for (final theme in [dark, light]) {
      expect(
        theme.snackBarTheme.backgroundColor,
        theme.colorScheme.inverseSurface,
      );
      expect(
        theme.dialogTheme.backgroundColor,
        theme.colorScheme.surfaceContainerHigh,
      );
    }
    expect(
      dark.dialogTheme.shape,
      const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(WkdShape.extraLarge)),
      ),
    );
  });
  test('dropdowns center their text with an even leading', () {
    final theme = wkdTheme(lightColorScheme, lightStatusColors);
    expect(
      theme.dropdownMenuTheme.textStyle?.leadingDistribution,
      TextLeadingDistribution.even,
    );
  });

  testWidgets('action chips show their icon like the other chips', (
    tester,
  ) async {
    final theme = wkdTheme(darkColorScheme, darkStatusColors);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: ActionChip(
            avatar: const Icon(Icons.add),
            label: const Text('Jump'),
            onPressed: () {},
          ),
        ),
      ),
    );

    final icon = tester.widget<RichText>(
      find.descendant(of: find.byType(Icon), matching: find.byType(RichText)),
    );
    expect(icon.text.style?.color, theme.colorScheme.onSurfaceVariant);
  });
}
