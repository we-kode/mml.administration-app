import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/federation/register.dart';
import 'package:provider/provider.dart';

/// Dialog to request the registration at a partner.
class PeerRegisterDialog extends StatelessWidget {
  /// Initializes the dialog.
  const PeerRegisterDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PeerRegisterViewModel>(
      create: (context) => PeerRegisterViewModel(),
      builder: (context, _) {
        var vm = Provider.of<PeerRegisterViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return FormPane(
          title: locales.requestRegistration,
          onClose: () => Navigator.pop(context, false),
          onSave: () => vm.request(context),
          saveLabel: locales.requestRegistrationSend,
          child: SizedBox(
            width: double.infinity,
            child: Form(
              key: vm.formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(locales.requestRegistrationInfo),
                  verticalSpacer,
                  TextFormField(
                    onFieldSubmitted: (_) => vm.request(context),
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: locales.peerUrl.required,
                      hintText: 'https://',
                    ),
                    keyboardType: TextInputType.url,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (value) => vm.validateUrl(value, locales),
                    onSaved: (value) => vm.baseUrl = value ?? '',
                  ),
                  verticalSpacer,
                  TextFormField(
                    onFieldSubmitted: (_) => vm.request(context),
                    decoration: InputDecoration(
                      labelText: locales.invitationCode.required,
                      hintText: 'XXXXX-XXXXX-XXXXX-XXXXX',
                    ),
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (value) => vm.validateCode(value, locales),
                    onSaved: (value) => vm.invitationCode = value ?? '',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
