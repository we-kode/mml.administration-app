import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/player/transcript_timeline.dart';
import 'package:mml_admin/components/forms/view_only.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/transcript_mode.dart';
import 'package:mml_admin/view_models/records/transcript.dart';

/// Transcript of a record, which an admin reads, edits, exports or creates
/// again. Edited texts are saved with the form of the record.
class TranscriptView extends StatefulWidget {
  /// The record of the transcript.
  final String recordId;

  /// The title of the record, used in the exported PDF.
  final String title;

  /// The view model of the transcript, which the form of the record saves.
  final TranscriptViewModel viewModel;

  /// Initializes the view.
  const TranscriptView({
    super.key,
    required this.recordId,
    required this.title,
    required this.viewModel,
  });

  @override
  State<TranscriptView> createState() => _TranscriptViewState();
}

class _TranscriptViewState extends State<TranscriptView> {
  TranscriptViewModel get _vm => widget.viewModel;
  Future<bool>? _loaded;
  TranscriptMode _mode = TranscriptMode.prepared;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loaded ??= _vm.init(context);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _loaded,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return snapshot.data!
            ? ListenableBuilder(listenable: _vm, builder: _content)
            : const SizedBox.shrink();
      },
    );
  }

  Widget _content(BuildContext context, Widget? _) {
    var locales = _vm.locales;
    var transcript = _vm.transcript;
    var segments = transcript?.segments ?? const [];
    var mode = _mode == TranscriptMode.timed && segments.isEmpty
        ? TranscriptMode.raw
        : _mode;
    var info = transcript == null
        ? ''
        : [
            if (transcript.prompt != null)
              '${locales.aiPreparation}: ${transcript.prompt}',
            if (transcript.isEdited) locales.transcriptEdited,
          ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ViewOnly(
              child: SegmentedButton<TranscriptMode>(
                segments: [
                  ButtonSegment(
                    value: TranscriptMode.prepared,
                    label: Text(locales.transcriptPrepared),
                  ),
                  ButtonSegment(
                    value: TranscriptMode.raw,
                    label: Text(locales.transcriptRaw),
                  ),
                  if (segments.isNotEmpty)
                    ButtonSegment(
                      value: TranscriptMode.timed,
                      label: Text(locales.transcriptTimed),
                    ),
                ],
                selected: {mode},
                showSelectedIcon: false,
                onSelectionChanged: (value) =>
                    setState(() => _mode = value.first),
              ),
            ),
            const Spacer(),
            if (_vm.canExport)
              IconButton(
                onPressed: () => _vm.exportPdf(widget.title),
                icon: const Icon(Symbols.picture_as_pdf),
                tooltip: locales.transcriptExportPdf,
              ),
            if (_vm.canReprocess)
              IconButton(
                onPressed: () => _vm.reprocess(context),
                icon: const Icon(Symbols.autorenew),
                tooltip: locales.transcriptReprocess,
              ),
          ],
        ),
        const SizedBox(height: WkdSpace.s4),
        if (mode == TranscriptMode.timed)
          TranscriptTimeline(recordId: widget.recordId, segments: segments),
        // Both texts stay in the form, so switching does not change its values.
        for (var (textMode, controller) in [
          (TranscriptMode.prepared, _vm.prepared),
          (TranscriptMode.raw, _vm.raw),
        ])
          Visibility(
            visible: mode == textMode,
            maintainState: true,
            child: _text(controller, info),
          ),
      ],
    );
  }

  Widget _text(TextEditingController controller, String info) {
    return TextField(
      controller: controller,
      readOnly: !_vm.canEdit,
      minLines: 12,
      maxLines: null,
      keyboardType: TextInputType.multiline,
      decoration: InputDecoration(
        hintText: _vm.locales.transcriptNone,
        helperText: info.isEmpty ? null : info,
      ),
    );
  }
}
