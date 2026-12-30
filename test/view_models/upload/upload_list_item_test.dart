import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/list_pill.dart';
import 'package:mml_admin/components/common/progress_ring.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/models/upload/upload_item.dart';
import 'package:mml_admin/theme/wkd_theme.dart';
import 'package:mml_admin/types/upload/upload_state.dart';
import 'package:mml_admin/view_models/upload/upload_list_item.dart';

void main() {
  testWidgets('shows the progress of an uploading file and the state of a '
      'failed one with its reason', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: wkdTheme(lightColorScheme, lightStatusColors),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    final uploading = UploadListItem(
      UploadItem(r'C:\music\Song.mp3', const [])
        ..state = UploadState.uploading
        ..progress = 0.4,
    );
    expect(uploading.getDisplayDescription(), 'Song.mp3');
    expect(uploading.getAvatar(context), isA<Center>());
    expect(
      ((uploading.getAvatar(context) as Center).child as ProgressRing).value,
      0.4,
    );

    final failed = UploadListItem(
      UploadItem('a.mp3', const [])
        ..state = UploadState.failed
        ..errors = ['UNEXPECTED'],
    );
    expect(failed.getAvatar(context), isNull);
    expect(failed.getMetadataWidget(context), isA<ListPill>());
    expect(failed.getSubtitle(context), isNot('a.mp3'));
  });
}
