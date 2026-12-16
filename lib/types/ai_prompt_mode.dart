/// How a transcript is prepared with a prompt.
abstract class AiPromptMode {
  /// The whole text is kept and formatted, e.g. lyrics by verses and chorus.
  static const int format = 0;

  /// The text is condensed into one summary, e.g. of a speech.
  static const int summarize = 1;

  /// All modes.
  static const List<int> values = [format, summarize];
}
