import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/common/subfilter.dart';

/// Base model with abstract methods that should be implemented by all models.
abstract class ModelBase {
  /// Indicates whether the model object is deletable.
  late bool isDeletable;

  /// Creates a new instance of the model.
  ///
  /// Shouldn't be used directly but be invoked by constructor of implementing
  /// model classes. Also the boolean [isDeletable] must be set here.
  ModelBase({this.isDeletable = true});

  /// Returns a display description of the model object, that
  /// can be used in widgets, e.g. lists.
  String getDisplayDescription();

  /// Returns an additional text, which will be shown in the display description of the model object, that
  /// can be used in widgets, e.g. lists.
  String? getDisplayDescriptionSuffix(BuildContext context) {
    return null;
  }

  /// Whether lists offer the model object for the selection of several items.
  /// Objects, which can be selected but not deleted, name the reason, see
  /// [getUndeletableReason].
  bool get isSelectable => isDeletable;

  /// Returns why the model object cannot be deleted or null, if there is no
  /// reason to show.
  String? getUndeletableReason(BuildContext context) {
    return null;
  }

  /// Returns the unique identifier of the model object.
  dynamic getIdentifier();

  /// Returns a subtitle of the model object or null if no subtitle was set.
  String? getSubtitle(BuildContext context) {
    return null;
  }

  /// Returns a widget shown instead of the [getSubtitle] text, e.g. to update
  /// it live, or null to show the text.
  Widget? getSubtitleWidget(BuildContext context) {
    return null;
  }

  /// Returns a note shown emphasized after the subtitle or null if no note
  /// was set.
  String? getSubtitleNote(BuildContext context) {
    return null;
  }

  /// Returns meta dara information, e.g. duration.
  String? getMetadata(BuildContext context) {
    return null;
  }

  /// Returns meta data information, e.g. genre or language.
  String? getSubMetadata(BuildContext context) {
    return null;
  }

  /// Returns the [getSubMetadata] text with its styles.
  TextSpan? getSubMetadataSpan(BuildContext context) {
    final text = getSubMetadata(context);
    return text == null ? null : TextSpan(text: text);
  }

  /// Returns a widget shown instead of the [getMetadata] text in the line of
  /// the title, e.g. to update it live, or null to show the text.
  Widget? getMetadataWidget(BuildContext context) {
    return null;
  }

  /// Returns a widget shown instead of the [getSubMetadata] text, e.g. to
  /// update it live, or null to show the text.
  Widget? getSubMetadataWidget(BuildContext context) {
    return null;
  }

  /// Returns the filter matching the elements of [getGroup] or null if the
  /// group can not be filtered.
  Subfilter? getGroupFilter() {
    return null;
  }

  /// Returns the group this item belongs to.
  String? getGroup(BuildContext context) {
    return null;
  }

  /// Returns a list of tags that should be shown in the list view.
  List<ModelBase>? getTags() {
    return null;
  }

  /// Returns an icon which can be used as prefix in list.
  Icon? getPrefixIcon(BuildContext context) {
    return null;
  }

  /// Returns the avatar to be shown in list.
  Widget? getAvatar(BuildContext context) {
    return null;
  }

  /// Returns the actions on this item with their icons and names, which its
  /// context menu offers.
  List<(IconData, String, VoidCallback)> getItemActions(BuildContext context) {
    return const [];
  }

  /// Icon of the item, where lists show it as tag of another item, or null
  /// for a plus.
  IconData? get tagIcon => null;

  /// Whether lists show the avatar on a square surface, like a cover.
  bool get framedAvatar => true;

  /// Returns some security information of the item.
  Widget? getSecureState(BuildContext context) {
    return null;
  }
}
