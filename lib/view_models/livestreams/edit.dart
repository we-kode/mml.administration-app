import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/progress_indicator.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/livestreams/audio_device.dart';
import 'package:mml_admin/models/livestreams/livestream.dart';
import 'package:mml_admin/models/livestreams/livestream_capabilities.dart';
import 'package:mml_admin/models/livestreams/livestream_channel.dart';
import 'package:mml_admin/models/livestreams/livestream_secret.dart';
import 'package:mml_admin/models/livestreams/livestream_source.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/models/livestreams/push_credentials.dart';
import 'package:mml_admin/services/group.dart';
import 'package:mml_admin/services/livestreams/livestream_hub.dart';
import 'package:mml_admin/services/livestreams/livestreams.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/services/secure_storage.dart';
import 'package:mml_admin/types/livestream_source_type.dart';

/// View model of the dialog, which creates or edits a livestream with its
/// source.
class LivestreamEditDialogViewModel extends ChangeNotifier {
  final LivestreamService _service;
  final GroupService _groupService = GroupService.getInstance();
  final List<StreamSubscription> _subscriptions = [];

  /// Key of the Livestream edit form.
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late BuildContext _context;

  LivestreamSourceType? _storedType;
  String? _storedSource;

  /// The Livestream to be created or edited.
  late Livestream stream;

  /// Locales of the application.
  late AppLocalizations locales;

  /// Whether the livestream was saved without closing the dialog, so the
  /// list has to be loaded again.
  bool saved = false;

  /// Flag that indicates whether the Livestream is successful loaded.
  bool loadedSuccessfully = false;

  /// Name of the server, at which encoders send.
  String server = '';

  /// Paths of the server for listening and sending.
  LivestreamCapabilities? capabilities;

  /// Sound cards of the server, loaded for sound card sources.
  List<AudioDevice>? devices;

  /// Channels of the channel server, loaded on request.
  List<LivestreamChannel>? channels;

  /// Credentials for sending, which are shown once after they were created.
  PushCredentials? pushCredentials;

  /// Error code of the last check or save of the source, null if none.
  String? sourceError;

  /// Cause of the failed check of the source with a hint how to fix it, null
  /// if unknown.
  String? sourceHint;

  /// Whether the last check of the source succeeded.
  bool tested = false;

  /// Whether a check or load is running.
  bool busy = false;

  /// Name of the Livestream name field in the errors response.
  final String nameField = 'Title';

  /// Map of errors from the server.
  Map<String, List<String>> errors = {};

  /// Initializes the view model.
  LivestreamEditDialogViewModel([LivestreamService? service])
    : _service = service ?? LivestreamService.getInstance();

  /// Whether the livestream exists already on the server.
  bool get exists => stream.recordId != null;

  /// Type of the source.
  LivestreamSourceType get type => stream.sourceType!;

  /// Initializes the ViewModel and loads the Livestream with the given [id] or
  /// creates an new Livestream model if the id is not passed.
  Future<bool> init(BuildContext context, String? id) async {
    locales = AppLocalizations.of(context)!;
    _context = context;
    server =
        await SecureStorageService.getInstance().get(
          SecureStorageService.serverNameStorageKey,
        ) ??
        '';

    try {
      capabilities = await _service.getCapabilities();
      await _load(id);
    } catch (e) {
      if (e is DioException && e.response?.statusCode == HttpStatus.notFound) {
        _showNotFound();
      }

      if (context.mounted) Navigator.pop(context, true);
      return false;
    }

    _listen();
    loadedSuccessfully = true;
    notifyListeners();
    return true;
  }

  Future<void> _load(String? id) async {
    stream = id == null
        ? Livestream(
            sourceType: LivestreamSourceType.httpPull,
            source: LivestreamSource(),
            kind: 0,
          )
        : await _service.getLivestream(id);
    stream.sourceType ??= LivestreamSourceType.httpPull;
    _storedType = id == null ? null : stream.sourceType;
    stream.source ??= LivestreamSource();
    stream.secret = LivestreamSecret();
    if (type.isLocal) {
      await _loadDevices();
    }
    markSaved();
  }

  void _listen() {
    final hub = LivestreamHubService.getInstance();
    _subscriptions.addAll([
      _onChange(hub.statusChanges, (c) => c.$1, (c) => stream.state = c.$2),
      _onChange(hub.listenerChanges, (c) => c.$1, (c) {
        stream.listeners = c.$2;
        stream.fallbackListeners = c.$3;
      }),
      _onChange(hub.diagnosticChanges, (c) => c.$1, (c) {
        stream.restarts = c.$2;
        stream.lastError = c.$3;
      }),
    ]);
  }

  StreamSubscription<T> _onChange<T>(
    Stream<T> changes,
    String Function(T) id,
    void Function(T) apply,
  ) => changes.listen((change) {
    if (id(change) == stream.recordId) {
      apply(change);
      notifyListeners();
    }
  });

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  // Requests may finish after the dialog was closed.
  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  /// Changes the type of the source. Fields of the former type are kept, but
  /// only those of the new type are sent.
  Future<void> changeType(LivestreamSourceType value) async {
    stream.sourceType = value;
    _resetCheck();
    if (value.isLocal) {
      stream.kind = 0;
      await _loadDevices();
    }
    notifyListeners();
  }

  Future<void> _loadDevices() async {
    try {
      devices ??= await _service.getDevices();
    } catch (_) {
      devices = [];
    }
  }

  /// Notifies the view, that a field changed, which changes other fields.
  void changed() {
    _resetCheck();
    notifyListeners();
  }

  void _resetCheck() {
    sourceError = null;
    sourceHint = null;
    tested = false;
  }

  /// Whether a token or password is sent unencrypted over http.
  bool get sendsSecretOverHttp =>
      type.hasUrl &&
      (stream.source!.url ?? '').trim().toLowerCase().startsWith('http://') &&
      (stream.hasSecret || !stream.secret!.isEmpty);

  /// Validates the display name.
  String? validateDisplayName(String? name) {
    var error = (name ?? '').trim().isNotEmpty
        ? null
        : locales.invalidDisplayName;
    return _addBackendErrors(nameField, error);
  }

  /// Validates the url of sources, which are connected by the server.
  String? validateUrl(String? url) {
    if (!type.hasUrl) {
      return null;
    }

    var uri = Uri.tryParse((url ?? '').trim());
    return uri == null || !uri.hasScheme || uri.host.isEmpty
        ? locales.livestreamInvalidUrl
        : null;
  }

  /// Validates the chosen sound card.
  String? validateDevice(String? device) =>
      type.isLocal && (device ?? '').isEmpty
      ? locales.livestreamNoDevice
      : null;

  /// Validates the chosen channel of a channel server.
  String? validateChannel(String? channel) =>
      type == LivestreamSourceType.channelServer && (channel ?? '').isEmpty
      ? locales.livestreamNoChannel
      : null;

  /// Number of inputs of the chosen sound card, 2 if unknown.
  int get deviceInputs =>
      devices
          ?.where((d) => d.device == stream.source!.device)
          .firstOrNull
          ?.channels ??
      2;

  /// Loads the channels of the channel server with the entered address and
  /// api key.
  Future<void> loadChannels() => _run(
    () async => channels = await _service.getChannels(
      stream.source!.url?.trim() ?? '',
      stream.secret!.token,
      stream.recordId,
    ),
  );

  /// Checks the source with the entered settings.
  Future<void> test() async {
    if (formKey.currentState!.validate()) {
      await _run(() async {
        final result = await _service.test(request());
        sourceError = result.code;
        sourceHint = reasonText(
          result.reason,
          status: result.status,
          contentType: result.contentType,
        );
        tested = sourceError == null;
      });
    }
  }

  /// Creates new credentials for sending and shows them once.
  Future<void> createPushCredentials() => _run(() async {
    pushCredentials = await _service.createPushCredentials(stream.recordId!);
    stream.hasPushSecret = true;
  });

  /// Removes the credentials for sending.
  Future<void> removePushCredentials() => _run(() async {
    await _service.removePushCredentials(stream.recordId!);
    pushCredentials = null;
    stream.hasPushSecret = false;
  });

  Future<void> _run(Future<void> Function() action) async {
    busy = true;
    _resetCheck();
    notifyListeners();
    try {
      await action();
    } on DioException catch (e) {
      sourceError = _code(e);
      sourceHint = null;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// Address, at which encoders send to the livestream with WHIP.
  String? get whipAddress => _ingestAddress(capabilities?.ingest?.whip);

  /// Address, at which broadcast software sends like to Icecast.
  String? get icecastAddress => _ingestAddress(capabilities?.ingest?.icecast);

  String? _ingestAddress(String? path) => exists && path != null
      ? LivestreamCapabilities.address(
          server,
          path,
          stream.recordId!,
        ).toString()
      : null;

  /// Address for RTMP with the [password] or null, if RTMP is switched off.
  String? rtmpAddress(String password) =>
      exists && capabilities?.ingest?.rtmp != null
      ? 'rtmp://$_host:${capabilities!.ingest!.rtmp}/ingest/${stream.recordId}'
            '?user=source&pass=$password'
      : null;

  /// Address for SRT with the [password] or null, if SRT is switched off.
  String? srtAddress(String password) =>
      exists && capabilities?.ingest?.srt != null
      ? 'srt://$_host:${capabilities!.ingest!.srt}'
            '?streamid=publish:ingest/${stream.recordId}:source:$password'
      : null;

  String get _host => Uri.parse('https://$server').host;

  /// Whether the source type was changed and not saved yet, so credentials
  /// for sending can not be created yet.
  bool get typeChanged => _storedType != type;

  /// Whether the source was changed and not saved yet, so starting and
  /// listening would still use the saved source.
  bool get sourceChanged => _sourceSignature() != _storedSource;

  /// Takes the current source as the saved one.
  @visibleForTesting
  void markSaved() => _storedSource = _sourceSignature();

  String _sourceSignature() => jsonEncode(
    request().toJson()
      ..remove('title')
      ..remove('groups'),
  );

  /// WHEP address of the livestream for listening.
  Uri? get whepAddress => exists && capabilities != null
      ? LivestreamCapabilities.address(
          server,
          capabilities!.whep,
          stream.recordId!,
        )
      : null;

  /// Returns the message for an error code of the server.
  String errorText(String code) => switch (code) {
    'INVALID_URL' => locales.livestreamInvalidUrl,
    'FORBIDDEN_HOST' => locales.livestreamForbiddenHost,
    'INVALID_DEVICE' || 'UNKNOWN_DEVICE' => locales.livestreamNoDevice,
    'INVALID_INPUTS' => locales.livestreamInvalidInputs,
    'INVALID_CHANNEL' => locales.livestreamNoChannel,
    'INVALID_TOKEN_NAME' => locales.livestreamInvalidTokenName,
    'NOT_TESTABLE' => locales.livestreamNotTestable,
    'SOURCE_UNREACHABLE' => locales.livestreamSourceUnreachable,
    'SOURCE_UNAUTHORIZED' => locales.livestreamSourceUnauthorized,
    'INVALID_RESPONSE' => locales.livestreamInvalidResponse,
    _ => locales.livestreamUnknownError,
  };

  /// Returns the cause with a hint for a [reason] of a failed check of the
  /// source, or null for an unknown reason.
  String? reasonText(String? reason, {int? status, String? contentType}) {
    final host = Uri.tryParse(stream.source?.url?.trim() ?? '')?.host ?? '';
    final type = contentType ?? '?';
    return switch (reason) {
      'HOST_NOT_FOUND' => locales.livestreamReasonHostNotFound(host),
      'CONNECTION_REFUSED' => locales.livestreamReasonConnectionRefused(host),
      'HOST_UNREACHABLE' => locales.livestreamReasonHostUnreachable(host),
      'TIMEOUT' => locales.livestreamReasonTimeout(host),
      'TLS_FAILED' => locales.livestreamReasonTlsFailed(host),
      'HTTP_ERROR' when status != null => locales.livestreamReasonHttpError(
        status,
      ),
      'TOO_MANY_REDIRECTS' => locales.livestreamReasonTooManyRedirects,
      'FORBIDDEN_TARGET' => locales.livestreamReasonForbiddenTarget,
      'UNSUPPORTED_FORMAT' => locales.livestreamReasonUnsupportedFormat(type),
      'NOT_A_PLAYLIST' => locales.livestreamReasonNotAPlaylist(type),
      'EMPTY_RESPONSE' => locales.livestreamReasonEmptyResponse,
      _ => null,
    };
  }

  /// Saves the livestream settings and closes the dialog or, if [close] is
  /// false, loads the saved livestream again to go on with it.
  void save({bool close = true}) async {
    var nav = Navigator.of(_context);

    showProgressIndicator();

    if (!loadedSuccessfully || !formKey.currentState!.validate()) {
      RouterService.getInstance().navigatorKey.currentState!.pop();
      return;
    }

    formKey.currentState!.save();

    var shouldClose = false;

    try {
      final id = await _service.update(request()) ?? stream.recordId;
      shouldClose = close || id == null;
      if (!shouldClose) {
        if (typeChanged) {
          pushCredentials = null;
        }
        await _load(id);
        formKey = GlobalKey<FormState>();
        saved = true;
        _resetCheck();
        notifyListeners();
      }
    } on DioException catch (e) {
      var statusCode = e.response?.statusCode;

      if (statusCode == HttpStatus.notFound) {
        _showNotFound();
        shouldClose = true;
      } else if (statusCode == HttpStatus.badRequest) {
        var data = e.response!.data;
        if (data is Map && data['errors'] is Map) {
          errors = (data['errors'] as Map).map(
            (key, value) => MapEntry(key.toString(), List<String>.from(value)),
          );
          formKey.currentState!.validate();
        } else {
          sourceError = _code(e);
          sourceHint = null;
          notifyListeners();
        }
      }
    } finally {
      RouterService.getInstance().navigatorKey.currentState!.pop();

      if (shouldClose) {
        nav.pop(true);
      }
    }
  }

  /// Returns the livestream with only the fields of the chosen source type.
  @visibleForTesting
  Livestream request() {
    final source = stream.source!;
    final secret = stream.secret!;
    return Livestream(
        recordId: stream.recordId,
        title: stream.title?.trim(),
        sourceType: type,
        kind: stream.kind,
        groups: stream.groups,
        source: LivestreamSource(
          url: type.hasUrl ? source.url?.trim() : null,
          device: type.isLocal ? source.device : null,
          inputs: type.isLocal ? source.inputs : null,
          channel: type == LivestreamSourceType.channelServer
              ? source.channel
              : null,
          headerName: type.hasTokenName ? _blank(source.headerName) : null,
          queryName: type.hasTokenName ? _blank(source.queryName) : null,
          onDemand: type.canConnectOnDemand && source.onDemand,
        ),
      )
      ..secret = type.hasUrl && !secret.isEmpty ? secret : null
      ..removeSecret = type.hasUrl && stream.removeSecret;
  }

  static String? _blank(String? value) =>
      (value ?? '').trim().isEmpty ? null : value!.trim();

  static void _showNotFound() {
    final messenger = MessengerService.getInstance();
    messenger.showMessage(messenger.notFound);
  }

  String _code(DioException e) {
    var data = e.response?.data;
    return data is Map && data['code'] is String
        ? data['code'] as String
        : 'UNKNOWN';
  }

  /// Loads all groups from the server.
  Future<ModelList> getGroups() async {
    return await _groupService.getMediaGroups(null, 0, -1);
  }

  /// Clears the errors from the backend for the field with the passed
  /// [fieldName].
  void clearBackendErrors(String fieldName) {
    errors.remove(fieldName);
  }

  String? _addBackendErrors(String fieldName, String? error) {
    if (errors.containsKey(fieldName) && errors[fieldName]!.isNotEmpty) {
      error = (error != null ? '$error\n' : '');
      error += errors[fieldName]!.join("\n");
    }

    return error;
  }
}
