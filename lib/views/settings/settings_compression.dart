import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:mml_admin/components/forms/save_and_close.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/view_models/settings/settings_compression.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Form to edit the default bitrate of uploaded records, shown in a side
/// sheet.
class SettingsCompressionScreen extends StatelessWidget {
  /// Initializes the instance.
  const SettingsCompressionScreen({super.key});

  /// Builds the form.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SettingsCompressionViewModel>(
      create: (context) => SettingsCompressionViewModel(),
      builder: (context, _) {
        var vm = Provider.of<SettingsCompressionViewModel>(
          context,
          listen: false,
        );
        var locales = AppLocalizations.of(context)!;

        return FormPane(
          title: locales.editBitrates,
          onClose: () => Navigator.pop(context, false),
          onSave: () => saveAndClose(context, vm.save),
          child: AsyncContent<bool>(
            load: () => vm.init(context),
            builder: (context, result) {
              return result
                  ? Form(
                      key: vm.uploadSettingsKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            onFieldSubmitted: (_) =>
                                saveAndClose(context, vm.save),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            textAlign: TextAlign.right,
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            decoration: InputDecoration(
                              labelText:
                                  '${vm.locales.defaults} ${vm.locales.compressionRate}',
                              hintText: vm.locales.compressionInfo,
                            ),
                            initialValue:
                                vm.settings.compressionRate?.toString() ?? '',
                            onChanged: (String? compressionRate) {
                              vm.clearBackendErrors(vm.compressionField);
                              vm.settings.compressionRate = int.tryParse(
                                (compressionRate ?? '0'),
                              );
                            },
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: vm.validateCompressionRate,
                          ),
                        ],
                      ),
                    )
                  : Container();
            },
          ),
        );
      },
    );
  }
}
