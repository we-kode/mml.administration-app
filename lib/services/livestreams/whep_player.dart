import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:mml_admin/services/secure_storage.dart';
import 'package:mml_admin/services/user.dart';
import 'package:mml_admin/types/whep_failure.dart';

/// Plays a livestream in real time with WHEP. Audio is played on the default
/// output device, video is rendered with [renderer].
class WhepPlayer {
  /// Time to establish the connection.
  static const Duration connectTimeout = Duration(seconds: 10);

  /// Longest wait for the gathering of the own addresses.
  static const Duration gatheringTimeout = Duration(seconds: 2);

  static const MethodChannel _audio = MethodChannel('mml_admin/audio');

  final Dio _dio = Dio();
  RTCPeerConnection? _connection;
  Uri? _session;
  Map<String, String> _headers = {};

  /// Renders the video of the livestream, while [start] was called with
  /// video.
  final RTCVideoRenderer renderer = RTCVideoRenderer();

  bool _rendererReady = false;

  /// Plays the livestream at the WHEP [url], with video if [video] is true.
  /// Throws a [WhepFailure] if the livestream can not be played.
  Future<void> start(Uri url, {required bool video}) async {
    await stop();
    await _selectDefaultOutput();
    if (video && !_rendererReady) {
      await renderer.initialize();
      _rendererReady = true;
    }

    final connection = await createPeerConnection({
      'sdpSemantics': 'unified-plan',
      'iceServers': [],
    });
    _connection = connection;
    final connected = Completer<void>();
    unawaited(connected.future.then((_) {}, onError: (_) {}));
    connection.onConnectionState = (state) {
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateConnected &&
          !connected.isCompleted) {
        connected.complete();
      } else if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed &&
          !connected.isCompleted) {
        connected.completeError(WhepFailure.network);
      }
    };
    connection.onTrack = (event) {
      if (event.track.kind == 'video' && event.streams.isNotEmpty) {
        renderer.srcObject = event.streams.first;
      }
    };

    try {
      final receive = RTCRtpTransceiverInit(
        direction: TransceiverDirection.RecvOnly,
      );
      await connection.addTransceiver(
        kind: RTCRtpMediaType.RTCRtpMediaTypeAudio,
        init: receive,
      );
      if (video) {
        await connection.addTransceiver(
          kind: RTCRtpMediaType.RTCRtpMediaTypeVideo,
          init: receive,
        );
      }
      await connection.setLocalDescription(await connection.createOffer());
      await _gathered(connection);
      final offer = await connection.getLocalDescription();
      final answer = await _post(url, offer!.sdp!, refreshed: false);
      await connection.setRemoteDescription(
        RTCSessionDescription(answer, 'answer'),
      );
      await connected.future.timeout(
        connectTimeout,
        onTimeout: () => throw WhepFailure.network,
      );
    } catch (e) {
      await stop();
      throw e is WhepFailure ? e : WhepFailure.network;
    }
  }

  /// Stops the playback and ends the session on the server.
  Future<void> stop() async {
    final connection = _connection;
    final session = _session;
    _connection = null;
    _session = null;
    if (_rendererReady) {
      renderer.srcObject = null;
    }
    await connection?.close();
    if (session != null) {
      unawaited(
        _dio
            .deleteUri(session, options: Options(headers: _headers))
            .then((_) {}, onError: (_) {}),
      );
    }
  }

  /// Stops the playback and releases the renderer.
  Future<void> dispose() async {
    await stop();
    if (_rendererReady) {
      await renderer.dispose();
    }
  }

  // WebRTC plays on the first output device on Windows, e.g. a virtual audio
  // cable, so the default output of Windows is chosen.
  static Future<void> _selectDefaultOutput() async {
    if (!Platform.isWindows) {
      return;
    }

    try {
      final id = await _audio.invokeMethod<String>('defaultOutput');
      final outputs = await Helper.audiooutputs;
      if (id != null && outputs.any((o) => o.deviceId == id)) {
        await Helper.selectAudioOutput(id);
      }
    } on Exception {
      // The first output device is used.
    }
  }

  Future<void> _gathered(RTCPeerConnection connection) async {
    if (connection.iceGatheringState ==
        RTCIceGatheringState.RTCIceGatheringStateComplete) {
      return;
    }

    final complete = Completer<void>();
    connection.onIceGatheringState = (state) {
      if (state == RTCIceGatheringState.RTCIceGatheringStateComplete &&
          !complete.isCompleted) {
        complete.complete();
      }
    };
    await complete.future.timeout(gatheringTimeout, onTimeout: () {});
  }

  Future<String> _post(Uri url, String offer, {required bool refreshed}) async {
    final store = SecureStorageService.getInstance();
    _headers = {
      'App-Key': '${await store.get(SecureStorageService.appKeyStorageKey)}',
      HttpHeaders.authorizationHeader:
          'Bearer ${await store.get(SecureStorageService.accessTokenStorageKey)}',
    };
    final Response<String> response;
    try {
      response = await _dio.postUri<String>(
        url,
        data: offer,
        options: Options(
          headers: {
            ..._headers,
            HttpHeaders.contentTypeHeader: 'application/sdp',
          },
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
        ),
      );
    } on DioException {
      throw WhepFailure.network;
    }

    switch (response.statusCode) {
      case 201:
        final location = response.headers.value(HttpHeaders.locationHeader);
        _session = location == null ? null : url.resolve(location);
        return response.data ?? '';
      case 401 when !refreshed:
        await UserService.getInstance().refreshToken();
        return _post(url, offer, refreshed: true);
      case 401 || 403:
        throw WhepFailure.unauthorized;
      case 400 || 404:
        throw WhepFailure.offline;
      default:
        throw WhepFailure.network;
    }
  }
}
