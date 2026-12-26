import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Translated messages for the errors of the server about livestreams.
extension LivestreamErrorLabels on AppLocalizations {
  /// Returns the message for an error [code] of the server.
  String livestreamError(String code) => switch (code) {
    'INVALID_URL' => livestreamInvalidUrl,
    'FORBIDDEN_HOST' => livestreamForbiddenHost,
    'INVALID_DEVICE' || 'UNKNOWN_DEVICE' => livestreamNoDevice,
    'INVALID_INPUTS' => livestreamInvalidInputs,
    'INVALID_CHANNEL' => livestreamNoChannel,
    'UNKNOWN_CHANNEL' => livestreamUnknownChannel,
    'INVALID_TOKEN_NAME' => livestreamInvalidTokenName,
    'NOT_TESTABLE' => livestreamNotTestable,
    'SOURCE_UNREACHABLE' => livestreamSourceUnreachable,
    'SOURCE_UNAUTHORIZED' => livestreamSourceUnauthorized,
    'INVALID_RESPONSE' => livestreamInvalidResponse,
    _ => livestreamUnknownError,
  };

  /// Returns the cause with a hint for a [reason] of a failed check of the
  /// source at the [host], or null for an unknown reason. The [status] and
  /// the [contentType] are those of the response of the source.
  String? livestreamReason(
    String? reason,
    String host, {
    int? status,
    String? contentType,
  }) {
    final type = contentType ?? '?';
    return switch (reason) {
      'HOST_NOT_FOUND' => livestreamReasonHostNotFound(host),
      'CONNECTION_REFUSED' => livestreamReasonConnectionRefused(host),
      'HOST_UNREACHABLE' => livestreamReasonHostUnreachable(host),
      'TIMEOUT' => livestreamReasonTimeout(host),
      'TLS_FAILED' => livestreamReasonTlsFailed(host),
      'HTTP_ERROR' when status != null => livestreamReasonHttpError(status),
      'TOO_MANY_REDIRECTS' => livestreamReasonTooManyRedirects,
      'FORBIDDEN_TARGET' => livestreamReasonForbiddenTarget,
      'UNSUPPORTED_FORMAT' => livestreamReasonUnsupportedFormat(type),
      'NOT_A_PLAYLIST' => livestreamReasonNotAPlaylist(type),
      'EMPTY_RESPONSE' => livestreamReasonEmptyResponse,
      'CHANNEL_NOT_LIVE' => livestreamReasonChannelNotLive,
      _ => null,
    };
  }
}
