import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/list_pill.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_prompt_template.dart';
import 'package:mml_admin/models/common/model_base.dart';

/// A prompt template shown in the list of templates. Built-in templates
/// cannot be deleted and are marked with a badge.
class AiTemplateItem extends ModelBase {
  /// The shown template.
  final AiPromptTemplate template;

  /// Initializes the item.
  AiTemplateItem(this.template) : super(isDeletable: !template.builtIn);

  @override
  String getDisplayDescription() => template.name;

  @override
  dynamic getIdentifier() => template.templateId;

  @override
  String? getSubtitle(BuildContext context) =>
      template.prompt.replaceAll('\n', ' ');

  @override
  Widget? getMetadataWidget(BuildContext context) {
    if (!template.builtIn) {
      return null;
    }

    var colors = Theme.of(context).colorScheme;
    return ListPill(
      text: AppLocalizations.of(context)!.aiBuiltIn,
      color: colors.secondaryContainer,
      textColor: colors.onSecondaryContainer,
    );
  }
}
