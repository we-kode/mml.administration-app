import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/types/upload/upload_errors.dart';
import 'package:mml_admin/types/upload/upload_state.dart';

/// Translated texts of the upload queue.
extension UploadTexts on AppLocalizations {
  /// Returns the translated reason of the error [key], which is a key of
  /// [RecordValidationErrors] or [UploadErrors].
  String uploadError(String key) => switch (key) {
    RecordValidationErrors.language => uploadInvalidLanguage,
    RecordValidationErrors.album => uploadInvalidAlbum,
    RecordValidationErrors.albums => uploadInvalidAlbums,
    RecordValidationErrors.artist => uploadInvalidArtist,
    RecordValidationErrors.cover => uploadInvalidCover,
    RecordValidationErrors.filename => uploadInvalidFilenameFormat,
    RecordValidationErrors.genre => uploadInvalidGenre,
    RecordValidationErrors.genres => uploadInvalidGenres,
    RecordValidationErrors.title => uploadInvalidTitle,
    RecordValidationErrors.number => uploadInvalidNumber,
    UploadErrors.tooLarge => uploadFileTooLarge,
    UploadErrors.invalidMp3 => invalidMp3File,
    UploadErrors.exists => uploadFileExists,
    UploadErrors.empty => invalidFileNoContent,
    _ => uploadValidFailed,
  };

  /// Returns the translated name of the [state].
  String uploadState(UploadState state) => switch (state) {
    UploadState.waiting => uploadStateWaiting,
    UploadState.uploading => uploadStateUploading,
    UploadState.done => uploadStateDone,
    UploadState.invalid => uploadStateInvalid,
    UploadState.failed => uploadStateFailed,
    UploadState.cancelled => uploadStateCancelled,
  };
}
