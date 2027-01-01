/// Requests the backup of an uploaded file.
class UploadBackup {
  /// Number of the session of the day or null.
  final int? session;

  /// Name of the session or null.
  final String? sessionName;

  /// Initializes the request.
  const UploadBackup({this.session, this.sessionName});

  /// Returns the json for the server.
  Map<String, dynamic> toJson() => {
    'session': session,
    'sessionName': sessionName,
  };
}
