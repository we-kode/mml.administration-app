import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/forms/save_and_close.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/tag_field.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/settings/settings_genre_bitrate.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Form to edit the bitrates of genres, shown in a side sheet.
class SettingsGenreBitrate extends StatelessWidget {
  /// Initializes the instance.
  const SettingsGenreBitrate({super.key});

  /// Builds the form.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SettingsGenreBitrateViewModel>(
      create: (context) => SettingsGenreBitrateViewModel(),
      builder: (context, _) {
        var vm = Provider.of<SettingsGenreBitrateViewModel>(
          context,
          listen: false,
        );
        var locales = AppLocalizations.of(context)!;

        return FormPane(
          title: locales.bitrates,
          onClose: () => Navigator.pop(context, false),
          onSave: () => saveAndClose(context, vm.save),
          actions: [
            IconButton(
              onPressed: vm.add,
              tooltip: locales.add,
              icon: const Icon(Symbols.add),
            ),
          ],
          child: AsyncContent<bool>(
            load: () => vm.init(),
            builder: (context, result) {
              return result
                  ? Consumer<SettingsGenreBitrateViewModel>(
                      builder: (context, vm, child) => Column(
                        spacing: WkdSpace.s3,
                        children: [
                          for (
                            var index = 0;
                            index < vm.bitrates.length;
                            index++
                          )
                            _row(context, vm, locales, index),
                        ],
                      ),
                    )
                  : Container();
            },
          ),
        );
      },
    );
  }

  Widget _row(
    BuildContext context,
    SettingsGenreBitrateViewModel vm,
    AppLocalizations locales,
    int index,
  ) {
    var bitrate = vm.bitrates[index];
    int? parse(String? value) {
      var rate = int.tryParse(value ?? '0');
      return (rate ?? 0) > 0 ? rate : null;
    }

    return Row(
      key: ObjectKey(bitrate),
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: WkdSpace.s3,
      children: [
        Expanded(
          child: TagField(
            label: locales.genre,
            value: bitrate.name,
            load: vm.getGenres,
            onChanged: (name) => bitrate.name = name,
            onSubmitted: () => saveAndClose(context, vm.save),
          ),
        ),
        SizedBox(
          width: _bitrateWidth,
          child: TextFormField(
            onFieldSubmitted: (_) => saveAndClose(context, vm.save),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textAlign: TextAlign.right,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: InputDecoration(labelText: locales.compressionRate),
            initialValue: bitrate.bitrate?.toString() ?? '',
            onSaved: (String? value) => bitrate.bitrate = parse(value),
            onChanged: (String? value) => bitrate.bitrate = parse(value),
          ),
        ),
        IconButton(
          onPressed: () => vm.remove(index),
          tooltip: locales.remove,
          icon: const Icon(Symbols.delete),
        ),
      ],
    );
  }
}

/// Width of the bitrate field (8rem).
const double _bitrateWidth = WkdSpace.s4 * 8;
