import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/models/roles/role.dart';
import 'package:mml_admin/models/users/user.dart';
import 'package:mml_admin/services/settings/admin_settings.dart';
import 'package:mml_admin/services/settings/appearance.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/common/router.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/common/secure_storage.dart';
import 'package:mml_admin/types/settings/app_language.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/groups/overview.dart';
import 'package:mml_admin/view_models/main/main.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/view_models/roles/overview.dart';
import 'package:mml_admin/view_models/settings/settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  DioException error(int status) {
    var options = RequestOptions();
    return DioException(
      requestOptions: options,
      response: Response(requestOptions: options, statusCode: status),
    );
  }

  group('permissions', () {
    late Object answer;
    late PermissionService service;

    setUp(() {
      service = PermissionService.test((
        path, {
        data,
        queryParameters,
        options,
      }) async {
        if (answer is DioException) throw answer;
        return Response(requestOptions: RequestOptions(), data: answer);
      });
    });

    test('grants only loaded permissions', () async {
      expect(service.can([Permissions.recordsView]), isFalse);
      answer = {
        'permissions': [Permissions.recordsView],
        'isSuperadmin': false,
      };
      await service.load();

      expect(service.can([Permissions.recordsView]), isTrue);
      expect(service.can([Permissions.recordsEdit]), isFalse);
      expect(service.rolesSupported, isTrue);
    });

    test('servers without roles grant everything', () async {
      answer = error(404);
      await service.load();

      expect(service.can([Permissions.recordsDelete]), isTrue);
      expect(service.rolesSupported, isFalse);
    });

    test('keeps the permissions on other errors', () async {
      answer = {
        'permissions': [Permissions.recordsView],
        'isSuperadmin': false,
      };
      await service.load();
      answer = error(500);
      await service.load();

      expect(service.can([Permissions.recordsView]), isTrue);
      expect(service.can([Permissions.recordsEdit]), isFalse);
    });
  });

  test('navigation only contains permitted pages', () {
    var permissions = PermissionService.getInstance()..clear();
    var vm = MainViewModel();
    expect(vm.routes, [SettingsViewModel.route]);

    permissions.permissions.value = const AdminPermissions(
      permissions: [Permissions.recordsView, Permissions.rolesView],
    );
    expect(vm.routes, [
      RecordsViewModel.route,
      RolesOverviewViewModel.route,
      SettingsViewModel.route,
    ]);

    permissions.permissions.value = AdminPermissions.all;
    expect(vm.routes, contains(GroupsOverviewViewModel.route));
    expect(vm.routes, isNot(contains(RolesOverviewViewModel.route)));
  });

  test('every page except the settings requires a permission', () {
    var router = RouterService.getInstance();
    expect(
      router.nestedRoutes.keys.toSet().difference(
        router.routePermissions.keys.toSet(),
      ),
      {SettingsViewModel.route},
    );
  });

  test('roles of an admin only contain id and name', () {
    var user = User.fromJson({
      'id': 1,
      'name': 'a',
      'roles': [
        {'id': 3, 'name': 'Editor'},
      ],
    });

    expect(user.roles!.single.name, 'Editor');
    expect(user.roles!.single.isDeletable, isTrue);
    expect(Role(isProtected: true).isDeletable, isFalse);
  });

  test('roles of an admin are sent as ids', () {
    expect(User(name: 'a', roles: [Role(id: 3)]).toJson()['roles'], [3]);
    expect(User(name: 'a').toJson().containsKey('roles'), isFalse);
  });

  group('personal settings', () {
    late List<(String?, dynamic)> requests;
    late Response<dynamic> stored;
    var storage = SecureStorageService.getInstance();

    AdminSettingsService service() => AdminSettingsService.test((
      path, {
      data,
      queryParameters,
      options,
    }) async {
      requests.add((options?.method, data));
      return stored;
    });

    setUp(() {
      requests = [];
      FlutterSecureStorage.setMockInitialValues({
        StorageKey.accessToken.key: 'token',
        StorageKey.language.key: AppLanguage.values.last.name,
      });
    });

    test('are applied from the server without sending them back', () async {
      var language = AppLanguage.values[1];
      stored = Response(
        requestOptions: RequestOptions(),
        statusCode: 200,
        data: {'language': language.name, 'unknown': 'x', 'r': 'token'},
      );
      await service().load();
      await Future<void>.delayed(const Duration(milliseconds: 1100));

      expect(AppearanceService.getInstance().language, language);
      expect(await storage.get(StorageKey.refreshToken), isNull);
      expect(requests.map((r) => r.$1), ['GET']);
    });

    test('of another admin on the device are not kept', () async {
      stored = Response(
        requestOptions: RequestOptions(),
        statusCode: 200,
        data: <String, dynamic>{},
      );
      await service().load();

      expect(await storage.get(StorageKey.language), isNull);
      expect(AppearanceService.getInstance().language, AppLanguage.system);
      expect(requests.map((r) => r.$1), ['GET']);
    });

    test(
      'the grouping, which older versions did not send, is kept and sent',
      () async {
        FlutterSecureStorage.setMockInitialValues({
          StorageKey.accessToken.key: 'token',
          StorageKey.recordGrouping.key: 'date',
        });
        stored = Response(
          requestOptions: RequestOptions(),
          statusCode: 200,
          data: {'language': AppLanguage.values.last.name},
        );
        await service().load();

        expect(await storage.get(StorageKey.recordGrouping), 'date');
        expect(requests.last.$1, 'PUT');
        expect((requests.last.$2 as Map)['recordGrouping'], 'date');
      },
    );

    test('the grouping of the server is applied', () async {
      FlutterSecureStorage.setMockInitialValues({
        StorageKey.accessToken.key: 'token',
        StorageKey.recordGrouping.key: 'date',
      });
      stored = Response(
        requestOptions: RequestOptions(),
        statusCode: 200,
        data: {'recordGrouping': 'dateAndAlbum'},
      );
      await service().load();

      expect(await storage.get(StorageKey.recordGrouping), 'dateAndAlbum');
      expect(requests.map((r) => r.$1), ['GET']);
    });

    test('of the device are stored if the server has none', () async {
      stored = Response(requestOptions: RequestOptions(), statusCode: 204);
      await service().load();

      expect(requests.last.$1, 'PUT');
      expect(requests.last.$2, {'language': AppLanguage.values.last.name});
    });

    test('are kept without a message, if the server refuses them', () async {
      Options? sent;
      var service = AdminSettingsService.test((
        path, {
        data,
        queryParameters,
        options,
      }) async {
        sent = options;
        throw DioException.connectionError(
          requestOptions: RequestOptions(),
          reason: 'Connection closed before full header was received',
        );
      });
      await service.save();

      expect(sent?.extra?[ApiService.silentKey], isTrue);
      expect(
        await storage.get(StorageKey.language),
        AppLanguage.values.last.name,
      );
    });

    test('are sent once after several changes', () async {
      stored = Response(requestOptions: RequestOptions(), statusCode: 200);
      service();
      await storage.set(StorageKey.folderView, 'true');
      await storage.set(StorageKey.cacheDuration, '30');
      await storage.set(StorageKey.clientId, 'client');
      await Future<void>.delayed(const Duration(milliseconds: 1100));

      expect(requests, hasLength(1));
      expect(requests.single.$2['cacheDuration'], '30');
      expect(requests.single.$2.containsKey('clientId'), isFalse);
    });
  });
}
