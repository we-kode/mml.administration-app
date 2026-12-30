import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/clients/connection_settings.dart';
import 'package:mml_admin/services/clients/clients.dart';

class SettingsConnectionViewModel extends ChangeNotifier {
  /// Current build context.
  late BuildContext _context;

  /// Key of the user edit form.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// Actual connection settings for client apps.
  late ConnectionSettings? connectionSettings;

  /// Initialize the registration client view model.
  Future<bool> init(BuildContext context) async {
    return Future<bool>.microtask(() async {
      _context = context;
      connectionSettings = await ClientService.getInstance()
          .getConnectionSettings();
      return true;
    });
  }

  /// Closes the view.
  void abort() {
    Navigator.of(_context).pop(false);
  }
}
