/// What the title of a record is created from.
abstract class AiTitleMode {
  /// The chat model names the topic of the whole content, e.g. of a speech.
  static const int content = 0;

  /// The title is the beginning of the text, e.g. the first line of a song.
  static const int beginning = 1;
}
