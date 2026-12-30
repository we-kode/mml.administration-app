/// What happens to a device, whose approval is left open.
enum PendingDecision {
  /// The device is deleted.
  reject,

  /// The device keeps waiting for the approval.
  later,
}
