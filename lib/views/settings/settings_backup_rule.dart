import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/backup/backup_parts_field.dart';
import 'package:mml_admin/components/common/inline_status.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/extensions/backup/backup_template.dart';
import 'package:mml_admin/extensions/settings/app_language.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/backup/backup_template.dart';
import 'package:mml_admin/types/common/inline_status_kind.dart';
import 'package:mml_admin/types/settings/app_language.dart';
import 'package:mml_admin/view_models/settings/settings_backup_rule.dart';
import 'package:provider/provider.dart';

/// Form for the folders and file names of the backup, shown in a side sheet.
/// They are composed of parts with a preview of the result.
class SettingsBackupRuleScreen extends StatelessWidget {
  /// View model of the form, created by the form if not set.
  final SettingsBackupRuleViewModel? viewModel;

  /// Initializes the form.
  const SettingsBackupRuleScreen({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return ChangeNotifierProvider<SettingsBackupRuleViewModel>(
      create: (_) => viewModel ?? SettingsBackupRuleViewModel(),
      builder: (context, _) {
        var vm = Provider.of<SettingsBackupRuleViewModel>(
          context,
          listen: false,
        );
        return FormPane(
          title: locales.backupNames,
          onClose: () => Navigator.pop(context, false),
          onSave: () async {
            var nav = Navigator.of(context);
            if (await vm.save()) {
              nav.pop(true);
            }
          },
          headerBottom: Consumer<SettingsBackupRuleViewModel>(
            builder: (context, vm, _) => _preview(context, vm),
          ),
          child: AsyncContent<bool>(
            load: () => vm.init(context),
            builder: (context, loaded) => loaded
                ? Consumer<SettingsBackupRuleViewModel>(
                    builder: (context, vm, _) => _form(context, vm),
                  )
                : const SizedBox.shrink(),
          ),
        );
      },
    );
  }

  Widget _preview(BuildContext context, SettingsBackupRuleViewModel vm) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    var preview = vm.preview;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: WkdSpace.s4,
        vertical: WkdSpace.s2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: WkdSpace.s1,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  locales.backupPreview,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (vm.isLoaded) _templates(context, vm),
            ],
          ),
          // Allows line breaks between the folders.
          Text(
            preview?.path.replaceAll('/', '/\u200b') ?? '…',
            semanticsLabel: preview?.path,
            style: theme.textTheme.bodyLarge,
          ),
          if (preview?.hasSimilarNames ?? false)
            InlineStatus(
              text: locales.backupSimilarNames,
              kind: InlineStatusKind.warning,
            ),
        ],
      ),
    );
  }

  Widget _templates(BuildContext context, SettingsBackupRuleViewModel vm) =>
      MenuAnchor(
        menuChildren: [
          for (var template in BackupTemplate.values)
            MenuItemButton(
              onPressed: () {
                vm.apply(template);
                FormPane.markChanged(context);
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(template.label(vm.locales)),
                  Text(
                    template.example(vm.locales),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
        ],
        builder: (context, menu, _) => TextButton.icon(
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          icon: const Icon(Symbols.arrow_drop_down),
          iconAlignment: IconAlignment.end,
          label: Text(vm.locales.backupUseTemplate),
        ),
      );

  Widget _form(BuildContext context, SettingsBackupRuleViewModel vm) {
    var locales = vm.locales;
    var folders = vm.rule.folders;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormSectionTitle(locales.backupFolders),
        for (var i = 0; i < folders.length; i++)
          Padding(
            key: ObjectKey(vm.folderKeys[i]),
            padding: const EdgeInsets.only(top: WkdSpace.s3),
            child: BackupPartsField(
              label: locales.backupFolderLevel(i + 1),
              parts: folders[i],
              onChanged: (parts) => vm.changeFolder(i, parts),
              suffix: IconButton(
                onPressed: () {
                  vm.removeFolder(i);
                  FormPane.markChanged(context);
                },
                icon: const Icon(Symbols.delete),
                tooltip: locales.backupRemoveLevel,
              ),
            ),
          ),
        if (folders.length < SettingsBackupRuleViewModel.maxFolders)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                vm.addFolder();
                FormPane.markChanged(context);
              },
              icon: const Icon(Symbols.add),
              label: Text(locales.backupAddLevel),
            ),
          ),
        FormSectionTitle(locales.backupFileName),
        const SizedBox(height: WkdSpace.s2),
        BackupPartsField(
          key: ObjectKey(vm.fileNameKey),
          label: locales.backupFileName,
          parts: vm.rule.fileName,
          onChanged: vm.changeFileName,
          validator: (parts) =>
              parts!.isEmpty ? locales.backupPartMissing : null,
        ),
        if (vm.rule.usesNames) ...[
          const SizedBox(height: WkdSpace.s4),
          DropdownButtonFormField<String>(
            key: ValueKey(vm.rule.language),
            initialValue: vm.rule.language,
            decoration: InputDecoration(labelText: locales.backupNamesLanguage),
            items: [
              for (var language in AppLanguage.values)
                if (language != AppLanguage.system)
                  DropdownMenuItem(
                    value: language.name,
                    child: Text(language.label(locales)),
                  ),
              if (!AppLanguage.values.any((l) => l.name == vm.rule.language))
                DropdownMenuItem(
                  value: vm.rule.language,
                  child: Text(vm.rule.language),
                ),
            ],
            onChanged: (language) => vm.changeLanguage(language!),
          ),
        ],
      ],
    );
  }
}
