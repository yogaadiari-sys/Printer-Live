import 'dart:async';

import 'package:piratetok_live/piratetok_live.dart';

import 'live_connector.dart';
import 'normalized_gift_event.dart';
import 'normalized_live_activity_event.dart';
import 'piratetok_gift_payload_adapter.dart';
import 'piratetok_live_activity_payload_adapter.dart';

/// The one active PirateTok connection, isolated behind PFP's own event model.
///
/// This adapter does not authorize automatic printing by itself. Downstream
/// processing must keep commonMsgIdVerified=false until real LIVE data proves
/// common.msgId is complete and stable.
typedef TikTokLiveClientFactory = TikTokLiveClient Function(String username);

final class TikTokLiveConnector implements LiveConnector {
  TikTokLiveConnector({TikTokLiveClientFactory? clientFactory})
      : _clientFactory =
            clientFactory ?? ((username) => TikTokLiveClient(username));

  final TikTokLiveClientFactory _clientFactory;
  final _adapter = const PirateTokGiftPayloadAdapter();
  final _activityAdapter = const PirateTokLiveActivityPayloadAdapter();
  final _connectionStates = StreamController<LiveConnectionState>.broadcast();
  final _giftEvents = StreamController<NormalizedGiftEvent>.broadcast();
  final _activityEvents =
      StreamController<NormalizedLiveActivityEvent>.broadcast();
  final _liveEnded = StreamController<String>.broadcast();
  final _errors = StreamController<Object>.broadcast();

  TikTokLiveClient? _client;
  Future<void>? _run;
  bool _started = false;
  bool _disposed = false;
  bool _disconnectRequested = false;
  bool _receivedDisconnected = false;
  bool _receivedLiveEnded = false;

  @override
  Stream<LiveConnectionState> get connectionStates => _connectionStates.stream;

  @override
  Stream<NormalizedGiftEvent> get giftEvents => _giftEvents.stream;

  @override
  Stream<NormalizedLiveActivityEvent> get activityEvents =>
      _activityEvents.stream;

  @override
  Stream<String> get liveEnded => _liveEnded.stream;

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
    final cleanUsername = username.trim().replaceFirst(RegExp(r'^@'), '');
    if (cleanUsername.isEmpty) {
      throw ArgumentError.value(username, 'username', 'must not be empty');
    }

    _started = true;
    _connectionStates.add(LiveConnectionState.connecting);

    final client = _clientFactory(cleanUsername);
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
      _receivedDisconnected = true;
      if (!_disposed) {
        _connectionStates.add(LiveConnectionState.disconnected);
      }
    });

    client.on(EventType.liveEnded, (event) {
      if (_disposed || _receivedLiveEnded) return;
      _receivedLiveEnded = true;
      if (event.roomId.trim().isEmpty) {
        _errors.add(StateError('TikTok LIVE end event has no room ID'));
      } else {
        _liveEnded.add(event.roomId);
      }
      // End-of-room is terminal; a network disconnect alone is not.
      client.disconnect();
    });

    client.on('error', (event) {
      if (_disposed) return;
      final message = event.data?['error'];
      _errors.add(
        StateError(
          message is String && message.isNotEmpty
              ? message
              : 'TikTok LIVE reported an unspecified error',
        ),
      );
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
          responseMessageMsgId: _identifier(data['responseMessageMsgId']),
          pushFrameLogId: _identifier(data['pushFrameLogId']),
        ),
      );

      if (normalized == null) {
        _errors.add(
          StateError('TikTok LIVE gift payload could not be normalized'),
        );
        return;
      }
      _giftEvents.add(normalized);
    });

    // Subscribe to convenience Follow/Share sub-events, not parent Social,
    // so the same source frame is not counted twice.
    const activityTypes = [
      EventType.follow,
      EventType.share,
      EventType.like,
      EventType.chat,
      EventType.join,
    ];
    for (final eventType in activityTypes) {
      client.on(eventType, (event) {
        if (_disposed) return;
        final data = event.data;
        if (data == null) {
          _errors.add(StateError('TikTok LIVE activity event has no data'));
          return;
        }
        final normalized = _activityAdapter.decode(
          eventType: eventType,
          roomId: event.roomId,
          data: data,
        );
        if (normalized == null) {
          _errors.add(
            StateError('TikTok LIVE activity payload could not be normalized'),
          );
          return;
        }
        _activityEvents.add(normalized);
      });
    }

    _run = client.connect().then<void>(
      (_) {
        if (!firstConnection.isCompleted) {
          if (_disconnectRequested) {
            firstConnection.complete();
          } else {
            firstConnection.completeError(
              StateError(
                'TikTok LIVE ended before the initial connection event',
              ),
            );
          }
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!firstConnection.isCompleted) {
          if (_disconnectRequested) {
            firstConnection.complete();
          } else {
            firstConnection.completeError(error, stackTrace);
          }
        } else if (!_disposed && !_disconnectRequested) {
          _errors.add(error);
        }
      },
    );

    try {
      await firstConnection.future;
    } catch (error) {
      if (_disconnectRequested) {
        client.disconnect();
        final run = _run;
        if (run != null) await run;
        _client = null;
        _run = null;
        if (!_disposed && !_receivedDisconnected) {
          _receivedDisconnected = true;
          _connectionStates.add(LiveConnectionState.disconnected);
        }
        return;
      }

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

    _disconnectRequested = true;
    client.disconnect();
    final run = _run;
    if (run != null) await run;

    _client = null;
    _run = null;
    if (!_disposed && !_receivedDisconnected) {
      _receivedDisconnected = true;
      _connectionStates.add(LiveConnectionState.disconnected);
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    await disconnect();
    _disposed = true;
    await _connectionStates.close();
    await _giftEvents.close();
    await _activityEvents.close();
    await _liveEnded.close();
    await _errors.close();
  }

  static String? _identifier(Object? value) {
    if (value is int) return value > 0 ? value.toString() : null;
    if (value is String) {
      final clean = value.trim();
      return clean.isNotEmpty && clean != '0' ? clean : null;
    }
    return null;
  }
}
