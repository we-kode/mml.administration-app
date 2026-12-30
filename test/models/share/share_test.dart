import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/share/share_link.dart';
import 'package:mml_admin/models/share/share_options.dart';
import 'package:mml_admin/models/share/share_rule.dart';
import 'package:mml_admin/models/share/share_settings.dart';

void main() {
  group('ShareOptions', () {
    test('allow listening by default', () {
      expect(ShareOptions().allowListening, isTrue);
    });
  });

  group('ShareLink', () {
    Map<String, dynamic> json() => {
      'id': 'l1',
      'createdAt': '2026-01-01T10:00:00Z',
      'expiresAt': '2026-01-02T10:00:00Z',
      'singleUse': true,
      'recordCount': 3,
    };

    test('parses allow listening', () {
      var link = ShareLink.fromJson({...json(), 'allowListening': true});

      expect(link.allowListening, isTrue);
      expect(link.singleUse, isTrue);
      expect(link.recordCount, 3);
    });

    test('links of older servers do not allow listening', () {
      expect(ShareLink.fromJson(json()).allowListening, isFalse);
    });
  });

  group('ShareRule', () {
    test('parses the criteria and builds the request from their ids', () {
      var rule = ShareRule.fromJson({
        'id': 'r1',
        'groups': [
          {'id': 'gr1', 'name': 'Choir'},
        ],
        'genres': [
          {'genreId': 'g1', 'name': 'Gospel'},
        ],
        'albums': [
          {'albumId': 'a1', 'albumName': 'Album'},
        ],
        'artists': [],
      });

      expect(rule.hasCriteria, isTrue);
      expect(rule.getDisplayDescription(), 'Gospel · Album');
      expect(rule.getTags(), hasLength(1));
      expect(rule.toRequest(), {
        'id': 'r1',
        'name': '',
        'groups': ['gr1'],
        'allRecords': false,
        'genres': ['g1'],
        'albums': ['a1'],
        'artists': [],
      });
    });

    testWidgets('shows the name and the criteria below it', (tester) async {
      ShareRule rule(String? name, {bool allRecords = false}) =>
          ShareRule.fromJson({
            'name': name,
            'allRecords': allRecords,
            'genres': [
              if (!allRecords) {'genreId': 'g1', 'name': 'Gospel'},
            ],
            'albums': [],
            'artists': [],
          });
      late BuildContext context;
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('en'),
          delegates: AppLocalizations.localizationsDelegates,
          child: Builder(
            builder: (c) {
              context = c;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pump();
      final locales = AppLocalizations.of(context)!;

      expect(rule('Choir').getDisplayDescription(), 'Choir');
      expect(rule('Choir').getSubtitle(context), 'Gospel');
      expect(rule('Choir').toRequest()['name'], 'Choir');
      expect(
        rule('Choir', allRecords: true).getSubtitle(context),
        locales.shareAllRecords,
      );
      for (final name in [null, '', ' ']) {
        expect(rule(name).getDisplayDescription(), 'Gospel');
        expect(rule(name).getSubtitle(context), locales.genre);
        expect(rule(name).toRequest()['name'], '');
      }
    });

    test('rule without criteria is detected', () {
      expect(ShareRule().hasCriteria, isFalse);
    });

    test('rule for all records needs no criteria', () {
      var rule = ShareRule.fromJson({
        'groups': [],
        'allRecords': true,
        'genres': [],
        'albums': [],
        'artists': [],
      });

      expect(rule.allRecords, isTrue);
      expect(rule.hasCriteria, isTrue);
      expect(rule.toRequest()['allRecords'], isTrue);
      expect(
        ShareRule.fromJson({
          'genres': [],
          'albums': [],
          'artists': [],
        }).allRecords,
        isFalse,
      );
    });
  });

  group('ShareSettings', () {
    test('defaults to single use links of the longest validity', () {
      var settings = ShareSettings.fromJson({});

      expect(settings.userSettingsAllowed, isFalse);
      expect(settings.userOptions.singleUse, isTrue);
      expect(settings.userOptions.allowListening, isTrue);
      expect(settings.userOptions.validForHours, 2160);
      expect(settings.searchLinkRetentionDays, 30);
    });

    test('round trips through json', () {
      var settings = ShareSettings.fromJson({
        'userSettingsAllowed': true,
        'userValidForHours': 24,
        'userSingleUse': false,
        'userAllowListening': false,
        'searchLinkRetentionDays': 7,
      });

      expect(settings.toJson(), {
        'userSettingsAllowed': true,
        'userValidForHours': 24,
        'userSingleUse': false,
        'userAllowListening': false,
        'searchLinkRetentionDays': 7,
      });
    });
  });
}
