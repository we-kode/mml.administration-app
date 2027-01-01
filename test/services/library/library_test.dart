import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/models/library/library_entry.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/library/covers.dart';
import 'package:mml_admin/services/library/library.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/library/library_section.dart';

import '../../util/fake_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeApi api;

  setUp(() {
    api = FakeApi();
    PermissionService.getInstance().permissions.value = AdminPermissions.all;
  });

  test('rename returns the entry with the same name', () async {
    var service = LibraryService.withApi(api);

    expect(await service.rename(LibrarySection.genres, 'a', 'New'), isNull);
    expect(api.requests.single.path, '/media/library/genres/a');
    expect(api.requests.single.data, {'name': 'New'});

    api.answers['/media/library/genres/a'] = (
      409,
      [
        {'id': 'b', 'name': 'new', 'records': 2, 'isDeletable': false},
      ],
    );
    var existing = await service.rename(LibrarySection.genres, 'a', 'New');
    expect((existing!.id, existing.records), ('b', 2));
  });

  test('other errors of a change are passed on', () async {
    api.answers['/media/library/albums/deleteList'] = (403, null);

    expect(
      () => LibraryService.withApi(api).delete(LibrarySection.albums, const []),
      throwsA(isA<DioException>()),
    );
  });

  test('lists load the unused entries of their section', () async {
    api.answers['/media/library/artists'] = (
      200,
      {
        'items': [
          {'id': 'a', 'name': 'Choir', 'isDeletable': true},
        ],
        'totalCount': 1,
      },
    );

    var list = await LibraryService.withApi(
      api,
    ).list(LibrarySection.artists, take: 10, unassigned: true);

    var entry = list.single as LibraryEntry;
    expect((entry.name, entry.isDeletable), ('Choir', true));
    expect(api.requests.single.query, {'take': 10, 'unassigned': true});
  });

  test('the catalog is hidden for older servers', () async {
    var service = LibraryService.withApi(api);
    await service.refresh();
    expect(service.supported.value, isTrue);

    api.answers['/media/cover'] = (404, null);
    await service.refresh();
    expect(service.supported.value, isFalse);
  });

  test('the catalog is only requested with a permission', () async {
    PermissionService.getInstance().permissions.value = const AdminPermissions(
      permissions: ['artists.view'],
    );
    var service = LibraryService.withApi(api);
    await service.refresh();
    expect(api.requests.single.path, '/media/library/artists');

    PermissionService.getInstance().permissions.value =
        const AdminPermissions();
    await service.refresh();
    expect(api.requests, hasLength(1));
    expect(service.supported.value, isFalse);
  });

  test('covers are loaded by the entry they are the default of', () async {
    api.answers['/media/cover'] = (
      200,
      {
        'items': [
          {
            'coverId': 'c',
            'fileName': 'a.jpg',
            'genres': [
              {'genreId': 'g', 'name': 'Song'},
            ],
          },
        ],
        'totalCount': 5,
      },
    );

    var (covers, total) = await CoverService.withApi(
      api,
    ).list(reference: (LibrarySection.genres, 'g'));

    expect((covers.single.isDefault, total), (true, 5));
    expect(api.requests.single.query, {'unassigned': false, 'genre': 'g'});
  });

  test('covers are saved with their image and criteria', () async {
    var service = CoverService.withApi(api);
    await service.save(Cover(name: ' Choir '), image: null);
    await service.save(Cover(coverId: 'c', name: null));

    expect(api.requests.map((r) => r.path), ['/media/cover', '/media/cover/c']);
    expect(api.requests.first.data, {
      'name': 'Choir',
      'genres': [],
      'artists': [],
      'albums': [],
    });
    expect(ApiService.silentKey, isNotEmpty);
  });
}
