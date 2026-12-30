import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:mml_admin/components/common/progress_ring.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';
import 'package:mml_admin/models/federation/transfer_progress.dart';
import 'package:mml_admin/view_models/records/edit.dart';

/// Synchronization of a record: the origin of a received one or the partners an own
/// one was sent to and the problems.
class RecordSyncTab extends StatelessWidget {
  /// View model of the form.
  final RecordEditViewModel vm;

  /// Initializes the tab.
  const RecordSyncTab({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var format = DateFormat.yMd().add_Hm();
    var problems = vm.sync.problems
        .map(
          (problem) => ListTile(
            dense: true,
            leading: Icon(
              Symbols.sync_problem,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(vm.locales.syncProblemWith(problem.instance)),
            subtitle: Text(
              [
                if (problem.error?.isNotEmpty ?? false) problem.error!,
                problem.failed || problem.nextAttemptAt == null
                    ? vm.locales.syncProblemFailed
                    : vm.locales.syncProblemRetry(
                        format.format(problem.nextAttemptAt!.toLocal()),
                      ),
              ].join('\n'),
            ),
          ),
        )
        .toList();

    if (!vm.isEditable) {
      var received = vm.sync.links
          .where((link) => link.direction == SyncDirection.incoming)
          .firstOrNull;
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(SyncDirection.icon(SyncDirection.incoming)),
        title: Text(vm.locales.receivedFrom(vm.record.ownerInstance ?? '')),
        subtitle: received != null
            ? Text(format.format(received.syncedAt.toLocal()))
            : null,
      );
    }

    var sent = vm.sync.links
        .where((link) => link.direction == SyncDirection.outgoing)
        .map(
          (link) => ListTile(
            dense: true,
            leading: Icon(SyncDirection.icon(SyncDirection.outgoing)),
            title: Text(link.instance ?? ''),
            subtitle: Text(format.format(link.syncedAt.toLocal())),
          ),
        )
        .toList();
    var transfers = vm.sync.transfers.map((transfer) {
      var fraction = transferFraction(transfer.transferred, transfer.size);
      return ListTile(
        dense: true,
        leading: fraction == null
            ? const Icon(Symbols.sync)
            : ProgressRing(value: fraction),
        title: Text(transfer.instance),
        subtitle: fraction == null
            ? Text(
                vm.locales.transferWaiting(
                  format.format(transfer.nextAttemptAt.toLocal()),
                ),
              )
            : null,
      );
    }).toList();
    var exclusions = vm.sync.exclusions
        .map(
          (exclusion) => ListTile(
            dense: true,
            leading: const Icon(Symbols.sync_disabled),
            title: Text(exclusion.instance),
            subtitle: Text(
              vm.locales.syncRevokedAt(
                format.format(exclusion.createdAt.toLocal()),
              ),
            ),
          ),
        )
        .toList();
    var button = !vm.canSync
        ? const SizedBox.shrink()
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (vm.sentTo.isNotEmpty)
                IconButton(
                  onPressed: () => vm.revokeSync(context),
                  icon: const Icon(Symbols.sync_disabled),
                  tooltip: vm.locales.revokeSync,
                ),
              IconButton(
                onPressed: () => vm.synchronize(context),
                icon: const Icon(Symbols.sync),
                tooltip: vm.locales.synchronize,
              ),
            ],
          );
    var details = [...problems, ...transfers, ...sent, ...exclusions];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                details.isEmpty
                    ? vm.locales.syncState
                    : [
                        if (sent.isNotEmpty)
                          vm.locales.syncSentCount(sent.length),
                        if (transfers.isNotEmpty)
                          vm.locales.syncPendingCount(transfers.length),
                        if (problems.isNotEmpty)
                          vm.locales.syncProblemCount(problems.length),
                        if (exclusions.isNotEmpty)
                          vm.locales.syncRevokedCount(exclusions.length),
                      ].join(' · '),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            button,
          ],
        ),
        ...details,
      ],
    );
  }
}
