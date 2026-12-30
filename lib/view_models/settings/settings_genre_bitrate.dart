import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/tag_field.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/settings/genre_bitrate.dart';
import 'package:mml_admin/services/records/record.dart';
import 'package:mml_admin/services/settings/record_settings.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

class SettingsGenreBitrateViewModel extends ChangeNotifier
    with DisposableNotifier {
  /// [RecordService] used to load data of the record settings.
  final RecordSettingsService _recordService =
      RecordSettingsService.getInstance();

  /// Current build context.
  late BuildContext _context;

  /// Available bitrates.
  // List<GenreBitrate> bitrates = List.empty(growable: true);
  List<GenreBitrate> bitrates = List.empty(growable: true);

  /// Initialize the registration client view model.
  Future<bool> init(BuildContext context) async {
    return Future<bool>.microtask(() async {
      _context = context;
      try {
        bitrates = await _recordService.loadBitrates();
      } catch (e) {
        // Catch all errors and do nothing, since handled by api service!
      }
      return true;
    });
  }

  /// Removes one element at [index].
  Future<void> remove(int index) async {
    final bitrate = bitrates[index];
    if (bitrate.genreId != null && bitrate.genreId!.isNotEmpty) {
      try {
        await _recordService.deleteBitrate(bitrate);
      } catch (e) {
        // Catch all errors and do nothing, since handled by api service!
      }
    }

    bitrates.removeAt(index);
    notifyListeners();
  }

  /// Returns the known genres, whose names contain the [text].
  Future<ModelList> getGenres(String text) =>
      RecordService.getInstance().getGenres(text, 0, suggestionsTake);

  /// Adds one new element.
  Future<void> add() async {
    bitrates.add(GenreBitrate());
    notifyListeners();
  }

  /// Takes the ids of the [saved] genres, so new and renamed ones can be
  /// removed while the form stays open.
  @visibleForTesting
  void assignGenreIds(List<GenreBitrate> saved) {
    for (var bitrate in bitrates) {
      bitrate.genreId =
          saved.where((s) => s.name == bitrate.name).firstOrNull?.genreId ??
          bitrate.genreId;
    }
  }

  /// Updates the registered client or aborts, if the user cancels the operation.
  Future<void> save() async {
    var nav = Navigator.of(_context);

    var shouldClose = false;

    try {
      await _recordService.updateBitrates(bitrates);
      shouldClose = true;
      assignGenreIds(await _recordService.loadBitrates());
    } catch (e) {
      // Catch all errors and do nothing, since handled by api service!
    } finally {
      if (shouldClose) {
        nav.pop(true);
      }
    }
  }

  /// Closes the view if user aborts registration view.
  Future<void> abort() async {
    var nav = Navigator.of(_context);
    nav.pop(false);
  }
}
