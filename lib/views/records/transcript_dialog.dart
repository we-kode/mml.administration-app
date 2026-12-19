import 'package:flutter/gestures.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/records/transcript.dart';
import 'package:provider/provider.dart';

/// Dialog, in which an admin reads and edits the transcript of a record.
class TranscriptDialog extends StatelessWidget {
  /// The record of the transcript.
  final String recordId;

  /// The title of the record, used in the exported PDF.
  final String title;

  /// Initializes the dialog.
  const TranscriptDialog({
    super.key,
    required this.recordId,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<TranscriptViewModel>(
      create: (context) => TranscriptViewModel(recordId),
      builder: (context, _) {
        var vm = Provider.of<TranscriptViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;
        return DefaultTabController(
          length: 2,
          child: AlertDialog(
            title: Text(locales.transcript),
            content: SizedBox(
              width: 720,
              height: 560,
              child: FutureBuilder(
                future: vm.init(context),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return snapshot.data!
                      ? _content(context, vm)
                      : const SizedBox.shrink();
                },
              ),
            ),
            actions: [
              if (vm.canExport)
                IconButton(
                  onPressed: () => vm.exportPdf(title),
                  icon: const Icon(Symbols.picture_as_pdf),
                  tooltip: locales.transcriptExportPdf,
                ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(locales.cancel),
              ),
              if (vm.canReprocess)
                OutlinedButton.icon(
                  onPressed: () => vm.reprocess(context),
                  icon: const Icon(Symbols.autorenew),
                  label: Text(locales.transcriptReprocess),
                ),
              if (vm.canEdit)
                FilledButton(
                  onPressed: () => vm.save(context),
                  child: Text(locales.save),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _content(BuildContext context, TranscriptViewModel vm) {
    var locales = vm.locales;
    var colors = Theme.of(context).colorScheme;
    var transcript = vm.transcript;
    var info = transcript == null
        ? locales.transcriptNone
        : [
            if (transcript.prompt != null)
              '${locales.aiPreparation}: ${transcript.prompt}',
            if (transcript.isEdited) locales.transcriptEdited,
          ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (info.isNotEmpty)
          Row(
            children: [
              Icon(Symbols.info, color: colors.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  info,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
            ],
          ),
        TabBar(
          tabs: [
            Tab(text: locales.transcriptPrepared),
            Tab(text: locales.transcriptRaw),
          ],
        ),
        const SizedBox(height: 8),
        // Dragging with the mouse selects text instead of switching the tab
        // or scrolling.
        Expanded(
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.stylus},
            ),
            child: TabBarView(
              physics: const NeverScrollableScrollPhysics(),
              children: [_editor(vm, vm.prepared), _editor(vm, vm.raw)],
            ),
          ),
        ),
      ],
    );
  }

  Widget _editor(TranscriptViewModel vm, TextEditingController controller) {
    return TextField(
      controller: controller,
      readOnly: !vm.canEdit,
      expands: true,
      maxLines: null,
      minLines: null,
      textAlignVertical: TextAlignVertical.top,
      keyboardType: TextInputType.multiline,
      decoration: const InputDecoration(border: OutlineInputBorder()),
    );
  }
}
