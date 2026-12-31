import 'dart:async';

import 'package:piratetok_live/piratetok_live.dart';

import 'live_connector.dart';
import 'normalized_gift_event.dart';
import 'piratetok_gift_payload_adapter.dart';

/// The one active PirateTok connection, isolated behind PFP's own event model.
///
/// This adapter does not authorize automatic printing by itself. Downstream
/// processing must keep commonMsgIdVerified=false until real LIVE data proves
/// common.msgId is complete and stable.
final class TikTokLiveConnector implements LiveConnector {
  TikTokLiveConnector();

  final _adapter = const PirateTokGiftPayloadAdapter();
  final _connectionStates =
      StreamController<LiveConnectionState>.broadcast();
  final _giftEvents = StreamController<NormalizedGiftEvent>.broadcast();
  final _errors = StreamController<Object>.broadcast();

  TikTokLiveClient? _client;
  Future<void>? _run;
  bool _started = false;
  bool _disposed = false;

  @override
  Stream<LiveConnectionState> get connectionStates =>
      _connectionStates.stream;

  @override
  Stream<NormalizedGiftEvent> get giftEvents => _giftEvents.stream;

  @override
  Stream<Object> get errors => _errors.stream;

  @override
  Future<void> connect({required String username}) async {
    if (_disposed) {
      throw StateError('TikTokLiveConnector has been disposed');
    }
    if (_started) {
      throw StateError('TikTokLiveConnector instances can connect only once');
    }
    final cleanUsername =
        username.trim().replaceFirst(RegExp(r'^@'), '');
    if (cleanUsername.isEmpty) {
      throw ArgumentError.value(username, 'username', 'must not be empty');
    }

    _started = true;
    _connectionStates.add(LiveConnectionState.connecting);

    final client = TikTokLiveClient(cleanUsername);
    final firstConnection = Completer<void>();
    _client = client;

    client.on(EventType.connected, (event) {
      if (_disposed) return;
      _connectionStates.add(LiveConnectionState.connected);
      if (!firstConnection.isCompleted) firstConnection.complete();
    });

    client.on(EventType.reconnecting, (_) {
      if (!_disposed) {
        _connectionStates.add(LiveConnectionState.reconnecting);
      }
    });

    client.on(EventType.disconnected, (_) {
      if (!_disposed) {
        _connectionStates.add(LiveConnectionState.disconnected);
      }
    });

    client.on('error', (event) {
      if (_disposed) return;
      final message = event.data?['error'];
      _errors.add(StateError(
        message is String && message.isNotEmpty
            ? message
            : 'TikTok LIVE reported an unspecified error',
      ));
    });

    client.on(EventType.gift, (event) {
      if (_disposed) return;
      final data = event.data;
      if (data == null) {
        _errors.add(StateError('TikTok LIVE gift event has no data'));
        return;
      }

      final normalized = _adapter.decode(
        roomId: event.roomId,
        data: data,
        metadata: TikTokEnvelopeMetadata(
          commonMsgId: _identifier(data['commonMsgId']),
          commonLogId: _identifier(data['commonLogId']),
          giftLogId: _identifier(data['giftLogId']),
          orderId: _identifier(data['orderId']),
          responseMessageMsgId:
              _identifier(data['responseMessageMsgId']),
          pushFrameLogId: _identifier(data['pushFrameLogId']),
        ),
      );

      if (normalized == null) {
        _errors.add(StateError(
          'TikTok LIVE gift payload could not be normalized',
        ));
        return;
      }
      _giftEvents.add(normalized);
    });

    _run = client.connect().then<void>(
      (_) {
        if (!firstConnection.isCompleted) {
          firstConnection.completeError(
            StateError('TikTok LIVE ended before the initial connection event'),
          );
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!firstConnection.isCompleted) {
          firstConnection.completeError(error, stackTrace);
        } else if (!_disposed) {
          _errors.add(error);
        }
      },
    );

    try {
      await firstConnection.future;
    } catch (error) {
      if (!_disposed) _connectionStates.add(LiveConnectionState.failed);
      client.disconnect();
      final run = _run;
      if (run != null) await run;
      _client = null;
      _run = null;
      rethrow;
    }
  }

  @override
  Future<void> disconnect() async {
    final client = _client;
    if (client == null) return;

    client.disconnect();
    final run = _run;
    if (run != null) await run;

    _client = null;
    _run = null;
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    await disconnect();
    _disposed = true;
    await _connectionStates.close();
    await _giftEvents.close();
    await _errors.close();
  }

  static String? _identifier(Object? value) {
    if (value is int) {
      return value > 0 ? value.toString() : null;
    }
    if (value is String) {
      final result = value.trim();
      return result.isNotEmpty && result != '0' ? result : null;
    }
    return null;
  }
}
