/// Names of files.
extension FileName on String {
  /// Returns the text as name of a file, in which all characters except
  /// letters, digits, '_' and '-' are replaced by '_'.
  String toFileName() =>
      replaceAll(RegExp(r'[^\p{L}\p{N}_-]+', unicode: true), '_');
}
