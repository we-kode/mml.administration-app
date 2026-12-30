import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/library/library_labels.dart';
import 'package:mml_admin/types/ai/ai_section.dart';
import 'package:mml_admin/types/library/library_section.dart';
import 'package:mml_admin/view_models/ai/ai.dart';
import 'package:mml_admin/view_models/federation/overview.dart';
import 'package:mml_admin/view_models/library/library.dart';
import 'package:mml_admin/view_models/main/main.dart';
import 'package:mml_admin/views/main/page_labels.dart';

/// Title of the shown page or of its shown section followed by the [count] of its
/// entries, if known.
class PageTitle extends StatelessWidget {
  /// View model of the main view.
  final MainViewModel vm;

  /// Title in place of the one of the page.
  final String? title;

  /// Number of the entries.
  final int? count;

  /// Initializes the widget.
  const PageTitle({super.key, required this.vm, this.title, this.count});

  @override
  Widget build(BuildContext context) {
    if (title != null) {
      return _text(context, title!);
    }

    var route = vm.selectedRoute;
    if (route == AiViewModel.route) {
      return ValueListenableBuilder<AiSection>(
        valueListenable: AiViewModel.selectedSection,
        builder: (context, section, _) =>
            _text(context, vm.locales.aiSection(section).$1),
      );
    }

    if (route == LibraryViewModel.route) {
      return ValueListenableBuilder<LibrarySection>(
        valueListenable: LibraryViewModel.selectedSection,
        builder: (context, section, _) =>
            _text(context, vm.locales.librarySection(section).$1),
      );
    }

    if (route == SyncOverviewViewModel.route) {
      return ValueListenableBuilder<SyncSection>(
        valueListenable: SyncOverviewViewModel.selectedSection,
        builder: (context, section, _) =>
            _text(context, vm.locales.syncSection(section).$1),
      );
    }

    return _text(context, vm.locales.page(route).$1);
  }

  Widget _text(BuildContext context, String title) {
    final count = this.count;
    var theme = Theme.of(context);
    var exact = count == null
        ? null
        : MaterialLocalizations.of(context).formatDecimal(count);
    var text = Text.rich(
      TextSpan(
        text: title,
        children: [
          if (count != null)
            TextSpan(
              text: '  ${_shortCount(count) ?? exact}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleLarge,
    );
    return count == null || _shortCount(count) == null
        ? text
        : Tooltip(message: exact, child: text);
  }

  /// Returns large [count]s shortened to thousands or millions, like 12k+,
  /// or null for counts below a thousand.
  static String? _shortCount(int count) => count >= 1000000
      ? '${count ~/ 1000000}M+'
      : count >= 1000
      ? '${count ~/ 1000}k+'
      : null;
}
