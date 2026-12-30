import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/federation/federation_error.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/federation/rule.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/federation/federation.dart';
import 'package:mml_admin/services/groups/group.dart';
import 'package:mml_admin/services/records/record.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model of the dialog to create or change a rule.
class RuleEditViewModel extends ChangeNotifier with DisposableNotifier {
  /// [FederationService] used to save the rule.
  final FederationService _service = FederationService.getInstance();

  /// [RecordService] used to load the selectable artists, albums and genres.
  final RecordService _recordService = RecordService.getInstance();

  /// The edited rule.
  final Rule rule;

  /// Initializes the view model to edit the [rule].
  RuleEditViewModel(this.rule);

  /// Indicates whether the rule assigns groups to received records.
  bool get isIncoming => rule.direction == SyncDirection.incoming;

  /// Loads all groups of the media service.
  Future<ModelList> getGroups() {
    return GroupService.getInstance().getMediaGroups(null, 0, -1);
  }

  /// Loads the partners with the passed [filter] starting at [offset] and
  /// loading [take] data.
  Future<ModelList> loadPeers({String? filter, int? offset, int? take}) {
    return _service.getPeers(filter, offset, take);
  }

  /// Loads the albums with the passed [filter] starting at [offset] and
  /// loading [take] data.
  Future<ModelList> loadAlbums({String? filter, int? offset, int? take}) {
    return _recordService.getAlbums(filter, offset, take);
  }

  /// Loads the artists with the passed [filter] starting at [offset] and
  /// loading [take] data.
  Future<ModelList> loadArtists({String? filter, int? offset, int? take}) {
    return _recordService.getArtists(filter, offset, take);
  }

  /// Loads the genres with the passed [filter] starting at [offset] and
  /// loading [take] data.
  Future<ModelList> loadGenres({String? filter, int? offset, int? take}) {
    return _recordService.getGenres(filter, offset, take);
  }

  /// Indicates whether the rule is new, so its direction can be chosen.
  bool get isNew => rule.ruleId == null;

  /// Changes the [direction] of the rule, see [SyncDirection].
  void directionChanged(int direction) {
    rule.direction = direction;
    notifyListeners();
  }

  /// Changes the groups received records are assigned to.
  void groupsChanged(List<Group> groups) {
    rule.groups = groups;
  }

  /// Saves the rule and closes the dialog.
  Future<void> save(BuildContext context) async {
    var nav = Navigator.of(context);
    var locales = AppLocalizations.of(context)!;
    try {
      await _service.saveRule(rule);
      nav.pop(true);
    } on FederationException catch (e) {
      MessengerService.getInstance().showMessage(e.message(locales));
    } catch (_) {
      // Errors are shown by the api service.
    }
  }
}
