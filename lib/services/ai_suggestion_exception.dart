/// Error of the AI while it suggests a value.
class AiSuggestionException implements Exception {
  /// The error of the API.
  final String message;

  /// Initializes the exception.
  const AiSuggestionException(this.message);

  @override
  String toString() => message;
}
