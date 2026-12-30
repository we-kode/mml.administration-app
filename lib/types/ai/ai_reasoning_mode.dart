/// How the reasoning of the chat model is configured in requests.
abstract class AiReasoningMode {
  /// No reasoning parameter is sent, the default of the model applies.
  static const int modelDefault = 0;

  /// The reasoning effort level is sent.
  static const int effort = 1;

  /// Thinking is switched on or off.
  static const int toggle = 2;

  /// All modes.
  static const List<int> values = [modelDefault, effort, toggle];
}
