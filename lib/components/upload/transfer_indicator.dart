import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/progress_ring.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/view_models/federation/transfer.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Shows the progress of the transfers of a record to partners, which is
/// updated with the federation events of the server. When a transfer is
/// finished, the indicator shows the new synchronization state of the record.
class TransferIndicator extends StatefulWidget {
  /// The record being sent.
  final Record record;

  /// Tooltip of the indicator.
  final String message;

  /// Icon shown within the progress.
  final IconData icon;

  /// Creates the icon of a synchronization state other than pending.
  final Widget? Function(BuildContext context) stateIcon;

  /// Initializes the indicator.
  const TransferIndicator({
    super.key,
    required this.record,
    required this.message,
    required this.icon,
    required this.stateIcon,
  });

  @override
  State<TransferIndicator> createState() => _TransferIndicatorState();
}

class _TransferIndicatorState extends State<TransferIndicator> {
  late final TransferViewModel _vm = TransferViewModel(widget.record);

  @override
  void didUpdateWidget(TransferIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    _vm.record = widget.record;
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) => _indicator(context),
  );

  Widget _indicator(BuildContext context) {
    if (!_vm.isPending) {
      return widget.stateIcon(context) ?? const SizedBox.shrink();
    }

    var colors = Theme.of(context).colorScheme;
    var value = _vm.progress;
    return Tooltip(
      message: widget.message,
      child: Container(
        width: value == null ? 20 : 26,
        height: value == null ? 20 : 26,
        decoration: BoxDecoration(
          color: colors.surface,
          shape: BoxShape.circle,
        ),
        child: value == null
            ? Stack(
                alignment: Alignment.center,
                children: [
                  const CircularProgressIndicator(strokeWidth: 2),
                  Icon(widget.icon, size: WkdSpace.s3, color: colors.primary),
                ],
              )
            : ProgressRing(value: value, size: WkdSpace.s4 * 1.625),
      ),
    );
  }
}
