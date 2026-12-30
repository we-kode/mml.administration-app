import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/wkd_password_field.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/account/change_password.dart';
import 'package:provider/provider.dart';

/// Screen to force the user to change his password on first login.
class ChangePasswordScreen extends StatelessWidget {
  /// Initializes the instance.
  const ChangePasswordScreen({super.key});

  /// Maximum width of the password card.
  static const double _maxWidth = WkdSpace.s4 * 27.5;

  /// Create the screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChangeNotifierProvider<ChangePasswordViewModel>(
        create: (context) => ChangePasswordViewModel(),
        builder: (context, _) {
          var vm = Provider.of<ChangePasswordViewModel>(context, listen: false);

          return AsyncContent<bool>(
            load: () => vm.init(context),
            builder: (context, result) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(WkdSpace.s6),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _maxWidth),
                    child: _card(context, vm),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Returns the card with the password form.
  Widget _card(BuildContext context, ChangePasswordViewModel vm) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WkdShape.extraLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(WkdSpace.s8),
        child: Form(
          key: vm.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                vm.locales.confirmAccount,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: WkdSpace.s6),
              WkdPasswordField(
                onFieldSubmitted: (_) => vm.confirmPassword(),
                decoration: InputDecoration(
                  labelText: vm.locales.actualPassword.required,
                  prefixIcon: const Icon(Symbols.lock),
                ),
                onSaved: (String? password) {
                  vm.actualPassword = password!;
                },
                onChanged: (String? password) {
                  vm.clearBackendErrors(vm.actualPasswordField);
                  vm.actualPassword = password;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: vm.validateActualPassword,
              ),
              verticalSpacer,
              WkdPasswordField(
                onFieldSubmitted: (_) => vm.confirmPassword(),
                decoration: InputDecoration(
                  labelText: vm.locales.newPassword.required,
                  prefixIcon: const Icon(Symbols.lock),
                ),
                onSaved: (String? password) {
                  vm.newPassword = password!;
                },
                onChanged: (String? password) {
                  vm.clearBackendErrors(vm.newPasswordField);
                  vm.newPassword = password;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: vm.validateNewPassword,
              ),
              verticalSpacer,
              WkdPasswordField(
                onFieldSubmitted: (_) => vm.confirmPassword(),
                decoration: InputDecoration(
                  labelText: vm.locales.confirmNewPassword.required,
                  prefixIcon: const Icon(Symbols.lock),
                ),
                onSaved: (String? password) {
                  vm.newConfirmPassword = password!;
                },
                onChanged: (String? password) {
                  vm.clearBackendErrors(vm.newPasswordField);
                  vm.newConfirmPassword = password;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: vm.validateConfirmPassword,
              ),
              const SizedBox(height: WkdSpace.s6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (vm.isCloseable) ...[
                    TextButton(
                      onPressed: vm.cancel,
                      child: Text(vm.locales.cancel),
                    ),
                    const SizedBox(width: WkdSpace.s2),
                  ],
                  FilledButton(
                    onPressed: vm.confirmPassword,
                    child: Text(vm.locales.save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
