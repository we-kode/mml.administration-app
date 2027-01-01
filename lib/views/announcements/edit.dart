import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/save_and_close.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/components/forms/date_time_field.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/announcements/announcement_severity.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/view_models/announcements/edit.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Dialog to create or edit an announcement shown to the clients.
class AnnouncementEditDialog extends StatelessWidget {
  /// Id of the announcement to edit or null to create a new one.
  final String? id;

  /// Initializes the dialog.
  const AnnouncementEditDialog({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AnnouncementEditViewModel>(
      create: (context) => AnnouncementEditViewModel(),
      builder: (context, _) {
        var vm = Provider.of<AnnouncementEditViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return FutureBuilder(
          future: vm.init(context, id),
          builder: (BuildContext context, AsyncSnapshot<bool> snapshot) =>
              Consumer<AnnouncementEditViewModel>(
                builder: (context, value, _) {
                  final loaded = snapshot.data ?? false;
                  return Form(
                    key: vm.formKey,
                    child: FormPane(
                      title: id != null
                          ? locales.editAnnouncement
                          : locales.createAnnouncement,
                      onClose: value.loadedSuccessfully
                          ? () => Navigator.pop(context, false)
                          : null,
                      onSave:
                          value.loadedSuccessfully &&
                              (value.canEdit || value.canAssign)
                          ? () => saveAndClose(context, vm.save)
                          : null,
                      tabs: loaded ? _tabs(context, vm) : [],
                      child: snapshot.hasData
                          ? null
                          : const Center(child: CircularProgressIndicator()),
                    ),
                  );
                },
              ),
        );
      },
    );
  }

  List<(Tab, Widget)> _tabs(
    BuildContext context,
    AnnouncementEditViewModel vm,
  ) {
    final locales = vm.locales;
    return [
      (Tab(text: locales.general), _general(context, vm)),
      (Tab(text: locales.groups), _groups(vm)),
      if (vm.canSelectClients) (Tab(text: locales.devices), _devices(vm)),
    ];
  }

  Widget _general(BuildContext context, AnnouncementEditViewModel vm) {
    var announcement = vm.announcement;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          enabled: vm.canEdit,
          initialValue: announcement.title,
          maxLength: 200,
          decoration: InputDecoration(labelText: vm.locales.title.required),
          onSaved: (value) => announcement.title = value?.trim(),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: vm.validateTitle,
        ),
        TextFormField(
          enabled: vm.canEdit,
          initialValue: announcement.message,
          minLines: 3,
          maxLines: null,
          decoration: InputDecoration(labelText: vm.locales.message.required),
          onSaved: (value) => announcement.message = value?.trim(),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: vm.validateMessage,
        ),
        verticalSpacer,
        Consumer<AnnouncementEditViewModel>(
          builder: (context, vm, _) => IgnorePointer(
            ignoring: !vm.canEdit,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: vm.announcement.severity,
                  decoration: InputDecoration(labelText: vm.locales.severity),
                  items: [
                    for (var severity in AnnouncementSeverity.values)
                      DropdownMenuItem(
                        value: severity,
                        child: Row(
                          children: [
                            Icon(AnnouncementSeverity.icon(severity)),
                            const SizedBox(width: WkdSpace.s2),
                            Text(
                              AnnouncementSeverity.text(severity, vm.locales),
                            ),
                          ],
                        ),
                      ),
                  ],
                  onChanged: vm.canEdit
                      ? (value) => vm.setSeverity(value!)
                      : null,
                ),
                verticalSpacer,
                WkdSwitchTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(vm.locales.limitPeriod),
                  subtitle: Text(
                    vm.hasPeriod
                        ? vm.locales.limitPeriodInfo
                        : vm.locales.validUntilDeleted,
                  ),
                  value: vm.hasPeriod,
                  onChanged: vm.canEdit ? vm.setHasPeriod : null,
                ),
                if (vm.hasPeriod) ...[
                  DateTimeField(
                    label: vm.locales.validFrom,
                    value: vm.announcement.validFrom,
                    onChanged: vm.setValidFrom,
                  ),
                  DateTimeField(
                    label: vm.locales.validTo,
                    value: vm.announcement.validTo,
                    onChanged: vm.setValidTo,
                  ),
                  if (vm.validatePeriod() != null)
                    Text(
                      vm.validatePeriod()!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _groups(AnnouncementEditViewModel vm) {
    var announcement = vm.announcement;
    return SelectionChecklist(
      label: vm.locales.announcementTargetInfo,
      load: vm.getGroups,
      selected: announcement.groups,
      editable: vm.canAssign,
      onChanged: (items) =>
          announcement.groups = items.map((e) => e as Group).toList(),
    );
  }

  Widget _devices(AnnouncementEditViewModel vm) {
    return SelectionChecklist(
      label: vm.locales.announcementTargetInfo,
      load: vm.getClients,
      selected: vm.selectedClients,
      onChanged: vm.setClients,
    );
  }
}
