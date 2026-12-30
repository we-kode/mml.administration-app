import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/clients/client.dart';
import 'package:mml_admin/models/clients/client_tag_filter.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/clients/clients.dart';
import 'package:mml_admin/services/settings/registration_settings.dart';
import 'package:mml_admin/types/clients/client_confirmation.dart';
import 'package:mml_admin/types/clients/confirmation_result.dart';
import 'package:mml_admin/view_models/clients/register.dart';

class _Settings extends Fake implements RegistrationSettingsService {
  @override
  final confirmation = ValueNotifier<ClientConfirmation?>(null);

  @override
  Future<void> refresh() async => confirmation.value = service.level;

  final _Service service;

  _Settings(this.service);
}

class _Service extends Fake implements ClientService {
  ConfirmationResult result = ConfirmationResult.confirmed;
  ClientConfirmation? level;
  late Client registered;
  List<Client> similar = [];
  final List<String> calls = [];

  @override
  Future<ConfirmationResult> confirmClient(
    String id, {
    String? code,
    bool withoutCode = false,
  }) async {
    calls.add('confirm $id $code $withoutCode');
    return result;
  }

  @override
  Future<Client> getClient(String id) async => registered;

  @override
  Future<ModelList> getClients(
    String? filter,
    int? offset,
    int? take,
    ClientTagFilter? tagfilter,
  ) async {
    calls.add('similar');
    return ModelList([...similar], 0, similar.length);
  }

  @override
  Future<void> deleteClients(List<String> clientIds) async =>
      calls.add('delete $clientIds');
}

void main() {
  late _Service service;

  ClientsRegisterViewModel create(ClientConfirmation confirmation) {
    service = _Service();
    return ClientsRegisterViewModel(service: service)
      ..client = Client(
        clientId: 'new',
        displayName: 'Phone',
        isApproved: false,
        confirmation: confirmation,
        showsCode: true,
      );
  }

  test('without a code similar clients are offered at once', () async {
    final vm = create(ClientConfirmation.off);

    await vm.stopAnimation();

    expect(service.calls, ['similar']);
    expect(vm.state, RegistrationState.register);
  });

  test('similar clients are offered only after the code', () async {
    final vm = create(ClientConfirmation.enter);
    service.similar = [Client(clientId: 'old', displayName: 'Phone')];

    await vm.stopAnimation();
    expect(vm.state, RegistrationState.confirm);
    expect(service.calls, isEmpty);

    service.result = ConfirmationResult.wrongCode;
    await vm.confirm(code: '1111');
    expect(vm.isCodeWrong, isTrue);
    expect(vm.state, RegistrationState.confirm);

    service.result = ConfirmationResult.confirmed;
    await vm.confirm(code: '0427');
    expect(vm.isCodeWrong, isFalse);
    expect(vm.state, RegistrationState.preCheck);
    expect(service.calls.last, 'similar');
  });

  test('shows the step of the code as set on the server', () async {
    service = _Service()..level = ClientConfirmation.enter;
    final vm = ClientsRegisterViewModel(
      service: service,
      settings: _Settings(service),
    );
    expect(vm.usesCode, isFalse);

    await vm.loadConfirmation();
    expect(vm.usesCode, isTrue);
  });

  test('the registered device decides on the step of the code', () async {
    service = _Service()
      ..registered = Client(
        clientId: 'new',
        displayName: 'Phone',
        isApproved: false,
        confirmation: ClientConfirmation.enter,
        showsCode: true,
      );
    final vm = ClientsRegisterViewModel(
      service: service,
      settings: _Settings(service),
    );

    vm.registerClient('new');
    await pumpEventQueue();
    await vm.loadConfirmation();
    expect(vm.usesCode, isTrue);

    await vm.confirm(code: '0427');
    expect(vm.state, RegistrationState.register);
    expect(vm.usesCode, isTrue);
  });

  test('rejecting deletes the device', () async {
    final vm = create(ClientConfirmation.compare);

    expect(await vm.reject(), isTrue);

    expect(service.calls, ['delete [new]']);
  });

  test('only the answer of a new server marks a client as waiting', () {
    Client read(Map<String, dynamic> json) =>
        Client.fromJson({'clientId': 'a', ...json});

    expect(read({}).isPending, isFalse);
    expect(read({'isApproved': true}).isPending, isFalse);
    final waiting = read({
      'isApproved': false,
      'confirmation': 'compare',
      'confirmationCode': '0427',
      'showsCode': true,
    });
    expect(waiting.isPending, isTrue);
    expect(waiting.confirmation, ClientConfirmation.compare);
    expect(waiting.toJson().keys, isNot(contains('isApproved')));
  });
}
