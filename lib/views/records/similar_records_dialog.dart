import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/record.dart';
import 'package:mml_admin/services/ai.dart';
import 'package:mml_admin/views/records/edit.dart';

/// Dialog showing the records similar to a record: versions with the same
/// title first, then records with similar transcripts. Tapping a record opens
/// it.
class SimilarRecordsDialog extends StatelessWidget {
  /// The record the shown records are similar to.
  final String recordId;

  /// The title of the record.
  final String title;

  /// Loads the similar records, the [AiService] if not set.
  final Future<List<Record>> Function(String recordId)? loader;

  /// Initializes the dialog.
  const SimilarRecordsDialog({
    super.key,
    required this.recordId,
    required this.title,
    this.loader,
  });

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text('${locales.similarRecords} · $title'),
      content: SizedBox(
        width: 640,
        height: 480,
        child: FutureBuilder<List<Record>>(
          future: (loader ?? AiService.getInstance().similar)(recordId),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }

            var records = snapshot.data ?? [];
            if (records.isEmpty) {
              return Center(child: Text(locales.noSimilarRecords));
            }

            return ListView.separated(
              itemCount: records.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) => _record(context, records[index]),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(locales.close),
        ),
      ],
    );
  }

  Widget _record(BuildContext context, Record record) {
    var details = [
      record.getSubtitle(context),
      if (record.date != null) DateFormat.yMd().format(record.date!.toLocal()),
      record.genre,
    ].whereType<String>().join(' · ');
    return ListTile(
      title: Text(record.title ?? '', overflow: TextOverflow.ellipsis),
      subtitle: Text(details, overflow: TextOverflow.ellipsis),
      trailing: Text(record.getMetadata(context) ?? ''),
      onTap: () => showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => RecordEditDialog(recordId: record.recordId!),
      ),
    );
  }
}
