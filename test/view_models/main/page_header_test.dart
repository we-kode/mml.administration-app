import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/view_models/main/page_header.dart';

void main() {
  test(
    'a page shows its controls in place of the search until it leaves',
    () async {
      final header = PageHeaderViewModel();
      final page = Object();
      const controls = Text('period');

      header.show(page, content: controls);
      await pumpEventQueue();
      expect(header.content, same(controls));
      expect(header.search, isNull);

      header.hide(page);
      await pumpEventQueue();
      expect(header.content, isNull);
      header.dispose();
    },
  );

  test('a page shows its own title and navigation until it leaves', () async {
    final header = PageHeaderViewModel();
    final page = Object();

    const navigation = Text('categories');
    header.show(page, title: 'Account', navigation: navigation);
    await pumpEventQueue();
    expect(header.title, 'Account');
    expect(header.navigation, same(navigation));

    header.hide(page);
    await pumpEventQueue();
    expect(header.title, isNull);
    expect(header.navigation, isNull);
    header.dispose();
  });
}
