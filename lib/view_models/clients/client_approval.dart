import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/clients/client.dart';
import 'package:mml_admin/services/clients/clients.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/types/clients/client_confirmation.dart';
import 'package:mml_admin/types/clients/confirmation_result.dart';

/// Confirms the code of a waiting device or rejects the device.
mixin ClientApproval on ChangeNotifier {
  /// Service the device is confirmed and rejected with.
  ClientService get clientService;

  /// The device to be approved.
  Client? get pendingClient;

  /// Whether the last entered code was wrong.
  bool isCodeWrong = false;

  /// Confirms the code of the device. Returns the result, or null if the
  /// server could not be asked.
  Future<ConfirmationResult?> confirm({
    String? code,
    bool withoutCode = false,
  }) async {
    ConfirmationResult? result;
    try {
      result = await clientService.confirmClient(
        pendingClient!.clientId!,
        code: code,
        withoutCode: withoutCode,
      );
    } catch (_) {
      // Errors are shown by the api service.
    }

    isCodeWrong = result == ConfirmationResult.wrongCode;
    if (result == ConfirmationResult.confirmed) {
      pendingClient!.confirmation = ClientConfirmation.off;
    } else if (result == ConfirmationResult.rejected) {
      final messenger = MessengerService.getInstance();
      messenger.showMessage(messenger.clientRejected);
    }
    notifyListeners();
    return result;
  }

  /// Rejects the device, which deletes it. Returns whether it worked.
  Future<bool> reject() async {
    try {
      await clientService.deleteClients([pendingClient!.clientId!]);
      return true;
    } catch (_) {
      return false;
    }
  }
}
