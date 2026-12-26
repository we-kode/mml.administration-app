import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/record.dart';
import 'package:mml_admin/services/ai.dart';

/// List of the records similar to a record: versions with the same title
/// first, then records with similar transcripts.
class SimilarRecordsView extends StatefulWidget {
  /// The record the shown records are similar to.
  final String recordId;

  /// Opens a shown record.
  final void Function(Record record) onOpen;

  /// Loads the similar records, the [AiService] if not set.
  final Future<List<Record>> Function(String recordId)? loader;

  /// Initializes the view.
  const SimilarRecordsView({
    super.key,
    required this.recordId,
    required this.onOpen,
    this.loader,
  });

  @override
  State<SimilarRecordsView> createState() => _SimilarRecordsViewState();
}

class _SimilarRecordsViewState extends State<SimilarRecordsView> {
  late final Future<List<Record>> _records =
      (widget.loader ?? AiService.getInstance().similar)(widget.recordId);

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return FutureBuilder<List<Record>>(
      future: _records,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        var records = snapshot.data ?? [];
        if (records.isEmpty) {
          return Center(child: Text(locales.noSimilarRecords));
        }

        return Column(
          children: [
            for (var i = 0; i < records.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              _record(context, records[i]),
            ],
          ],
        );
      },
    );
  }

  Widget _record(BuildContext context, Record record) {
    var details = [
      record.getSubtitle(context),
      if (record.date != null) DateFormat.yMd().format(record.date!.toLocal()),
      record.genre,
    ].whereType<String>().join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(record.title ?? '', overflow: TextOverflow.ellipsis),
      subtitle: Text(details, overflow: TextOverflow.ellipsis),
      trailing: Text(record.getMetadata(context) ?? ''),
      onTap: () => widget.onOpen(record),
    );
  }
}
