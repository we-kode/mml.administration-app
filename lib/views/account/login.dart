import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/components/forms/wkd_password_field.dart';
import 'package:mml_admin/gen/assets.gen.dart';
import 'package:mml_admin/models/users/user.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/account/login.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/theme/wkd_size.dart';

/// Login screen where user can pass his login information and get logged in to
/// the administration application.
class LoginScreen extends StatelessWidget {
  /// Initializes the instance.
  const LoginScreen({super.key});

  /// Maximum width of the login card.
  static const double _maxWidth = WkdSpace.s4 * 27.5;

  /// Builds the screen with the login form.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChangeNotifierProvider<LoginViewModel>(
        create: (context) => LoginViewModel(),
        builder: (context, _) {
          var vm = Provider.of<LoginViewModel>(context, listen: false);
          return AsyncContent<User>(
            load: () => vm.init(context),
            builder: (context, result) {
              // Redirect the user to the change password view, if the user is
              // logged in on startup and hence the user id is set.
              var user = result;
              if (user.id != null) {
                Future.microtask(() async {
                  await vm.afterLogin(user);
                });
                return Container();
              }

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

  /// Returns the card with the logo and the login form.
  Widget _card(BuildContext context, LoginViewModel vm) {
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
              Row(
                spacing: WkdSpace.s3,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(WkdShape.medium),
                    child: Assets.images.logo.image(
                      width: WkdSize.control,
                      height: WkdSize.control,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      vm.locales.login,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: WkdSpace.s4),
              TextFormField(
                autofocus: true,
                autofillHints: const [AutofillHints.username],
                onFieldSubmitted: (_) => vm.login(),
                decoration: InputDecoration(
                  labelText: vm.locales.username.required,
                  prefixIcon: const Icon(Symbols.person),
                ),
                onSaved: (String? username) {
                  vm.username = username!;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: vm.validateUsername,
              ),
              verticalSpacer,
              WkdPasswordField(
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => vm.login(),
                decoration: InputDecoration(
                  labelText: vm.locales.password.required,
                  prefixIcon: const Icon(Symbols.lock),
                ),
                onSaved: (String? password) {
                  vm.password = password!;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: vm.validatePassword,
              ),
              verticalSpacer,
              Consumer<LoginViewModel>(
                builder: (context, vm, _) => _advanced(vm),
              ),
              const SizedBox(height: WkdSpace.s6),
              FilledButton(onPressed: vm.login, child: Text(vm.locales.login)),
            ],
          ),
        ),
      ),
    );
  }

  /// Returns the toggle of the advanced settings and the settings. Hidden
  /// settings stay in the form, so they are validated and saved as well.
  Widget _advanced(LoginViewModel vm) {
    var expanded = vm.advancedExpanded;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: vm.toggleAdvanced,
            icon: Icon(expanded ? Symbols.expand_less : Symbols.expand_more),
            label: Text(vm.locales.advanced),
          ),
        ),
        Visibility(
          visible: expanded,
          maintainState: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              verticalSpacer,
              TextFormField(
                onFieldSubmitted: (_) => vm.login(),
                decoration: InputDecoration(
                  labelText: vm.clientIdLabel,
                  prefixIcon: const Icon(Symbols.credit_score),
                ),
                onSaved: (String? clientId) {
                  vm.clientId = clientId;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: vm.validateClientId,
                onChanged: (String? clientId) {
                  vm.clientId = clientId;
                },
              ),
              verticalSpacer,
              TextFormField(
                onFieldSubmitted: (_) => vm.login(),
                decoration: InputDecoration(
                  labelText: vm.serverNameLabel,
                  prefixIcon: const Icon(Symbols.storage),
                ),
                onSaved: (String? serverName) {
                  vm.serverName = serverName;
                },
                validator: vm.validateServerName,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                onChanged: (String? serverName) {
                  vm.serverName = serverName;
                },
              ),
              verticalSpacer,
              TextFormField(
                onFieldSubmitted: (_) => vm.login(),
                decoration: InputDecoration(
                  labelText: vm.appKeyLabel,
                  prefixIcon: const Icon(Symbols.vpn_key),
                ),
                onSaved: (String? appKey) {
                  vm.appKey = appKey;
                },
                validator: vm.validateAppKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                onChanged: (String? appKey) {
                  vm.appKey = appKey;
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
