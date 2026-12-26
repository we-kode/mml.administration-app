/// Steps of the AI processing of a record in their order.
abstract class AiJobStep {
  /// The audio is transcribed.
  static const int transcribe = 0;

  /// The transcript is prepared with the prompt of the genre.
  static const int prepare = 1;

  /// A title is generated.
  static const int title = 2;

  /// The embeddings for the semantic search are computed.
  static const int embed = 3;

  /// All steps in their order.
  static const List<int> all = [transcribe, prepare, title, embed];
}
