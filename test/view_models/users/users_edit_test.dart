import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/users/user.dart';
import 'package:mml_admin/view_models/users/edit.dart';

void main() {
  test('an existing user keeps the password until one is entered', () {
    var vm = UsersEditDialogViewModel()
      ..locales = lookupAppLocalizations(const Locale('en'))
      ..user = User(id: 1);
    expect(vm.keepsPassword, isTrue);
    expect(vm.passwordLabel, vm.locales.passwordUnchanged);

    vm.password = 'secret';
    expect(vm.keepsPassword, isFalse);
    expect(vm.passwordLabel, vm.locales.password);

    vm.password = '';
    expect(vm.keepsPassword, isTrue);

    vm.user = User();
    expect(vm.keepsPassword, isFalse);
  });
}
