import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/inline_status.dart';
import 'package:mml_admin/components/forms/connection_test.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/common/inline_status_kind.dart';
import 'package:mml_admin/view_models/settings/settings_ai.dart';

/// Button, which tests the connection to an [api] with the entered settings,
/// and its result.
class AiApiTest extends StatelessWidget {
  /// View model of the settings.
  final SettingsAiViewModel vm;

  /// Name of the api.
  final String api;

  /// Initializes the test.
  const AiApiTest({super.key, required this.vm, required this.api});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: WkdSpace.s2),
      child: ConnectionTest(
        label: vm.locales.aiTest,
        tooltip: vm.locales.aiTestInfo,
        testing: vm.testing.contains(api),
        onTest: () => vm.test(api),
        result: switch (vm.results[api]) {
          var result? => _result(vm.locales, result),
          null => null,
        },
      ),
    );
  }

  Widget _result(
    AppLocalizations locales,
    ({bool success, String message, int? statusCode}) result,
  ) {
    return result.success
        ? InlineStatus(
            text: locales.aiTestSuccess,
            kind: InlineStatusKind.success,
          )
        : result.statusCode == 429
        ? InlineStatus(
            text: locales.aiTestRateLimited(result.message),
            kind: InlineStatusKind.warning,
          )
        : InlineStatus(
            text: locales.aiTestFailed(result.message),
            kind: InlineStatusKind.error,
          );
  }
}
