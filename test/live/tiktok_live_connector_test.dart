import 'dart:async';

import 'package:pfp_printer/pfp_printer.dart';
import 'package:piratetok_live/piratetok_live.dart';
import 'package:test/test.dart';

class _FakeTikTokLiveClient extends TikTokLiveClient {
  _FakeTikTokLiveClient() : super('test_user');

  final _connectCompleter = Completer<String>();
  final _listeners = <String, List<void Function(TikTokEvent)>>{};
  bool disconnectCalled = false;

  @override
  Future<String> connect() => _connectCompleter.future;

  @override
  void on(String eventType, void Function(TikTokEvent) handler) {
    _listeners.putIfAbsent(eventType, () => []).add(handler);
  }

  void emit(String eventType, TikTokEvent event) {
    for (final handler in _listeners[eventType] ?? const []) {
      handler(event);
    }
  }

  @override
  void disconnect() {
    disconnectCalled = true;
    if (!_connectCompleter.isCompleted) {
      emit(
        EventType.disconnected,
        const TikTokEvent(EventType.disconnected, null, 'room-1'),
      );
      _connectCompleter.complete('room-1');
    }
  }
}

void main() {
  test('disconnect before first connection completes cleanly', () async {
    final fakeClient = _FakeTikTokLiveClient();
    final connector = TikTokLiveConnector(
      clientFactory: (_) => fakeClient,
    );
    final states = <LiveConnectionState>[];
    final endedRooms = <String>[];
    final statesReceived = Completer<void>();
    final subscription = connector.connectionStates.listen((state) {
      states.add(state);
      if (states.length == 2 && !statesReceived.isCompleted) {
        statesReceived.complete();
      }
    });
    final endedSubscription = connector.liveEnded.listen(endedRooms.add);

    final connecting = connector.connect(username: 'test_user');
    await Future<void>.delayed(Duration.zero);
    await connector.disconnect();
    await connecting;
    await statesReceived.future.timeout(const Duration(seconds: 1));

    expect(fakeClient.disconnectCalled, isTrue);
    expect(endedRooms, isEmpty);
    expect(
      states,
      [LiveConnectionState.connecting, LiveConnectionState.disconnected],
    );

    await subscription.cancel();
    await endedSubscription.cancel();
    await connector.dispose();
  });

  test('liveEnded is distinct from network disconnect and stops reconnect',
      () async {
    final fakeClient = _FakeTikTokLiveClient();
    final connector = TikTokLiveConnector(
      clientFactory: (_) => fakeClient,
    );
    final states = <LiveConnectionState>[];
    final endedRooms = <String>[];
    final endedReceived = Completer<void>();
    final disconnectedReceived = Completer<void>();
    final stateSubscription = connector.connectionStates.listen((state) {
      states.add(state);
      if (state == LiveConnectionState.disconnected &&
          !disconnectedReceived.isCompleted) {
        disconnectedReceived.complete();
      }
    });
    final endedSubscription = connector.liveEnded.listen((roomId) {
      endedRooms.add(roomId);
      if (!endedReceived.isCompleted) endedReceived.complete();
    });

    final connecting = connector.connect(username: 'test_user');
    await Future<void>.delayed(Duration.zero);
    fakeClient.emit(
      EventType.connected,
      const TikTokEvent(EventType.connected, null, 'room-1'),
    );
    await connecting;

    fakeClient.emit(
      EventType.liveEnded,
      const TikTokEvent(EventType.liveEnded, {'action': 3}, 'room-1'),
    );
    // Duplicate terminal frames must not publish a second end-of-room signal.
    fakeClient.emit(
      EventType.liveEnded,
      const TikTokEvent(EventType.liveEnded, {'action': 3}, 'room-1'),
    );
    await endedReceived.future.timeout(const Duration(seconds: 1));
    await disconnectedReceived.future.timeout(const Duration(seconds: 1));

    expect(endedRooms, ['room-1']);
    expect(fakeClient.disconnectCalled, isTrue);
    expect(
      states,
      [
        LiveConnectionState.connecting,
        LiveConnectionState.connected,
        LiveConnectionState.disconnected,
      ],
    );

    await stateSubscription.cancel();
    await endedSubscription.cancel();
    await connector.dispose();
  });

  test('network reconnect and disconnect do not imply that LIVE has ended',
      () async {
    final fakeClient = _FakeTikTokLiveClient();
    final connector = TikTokLiveConnector(
      clientFactory: (_) => fakeClient,
    );
    final states = <LiveConnectionState>[];
    final endedRooms = <String>[];
    final disconnectedReceived = Completer<void>();
    final stateSubscription = connector.connectionStates.listen((state) {
      states.add(state);
      if (state == LiveConnectionState.disconnected &&
          !disconnectedReceived.isCompleted) {
        disconnectedReceived.complete();
      }
    });
    final endedSubscription = connector.liveEnded.listen(endedRooms.add);

    final connecting = connector.connect(username: 'test_user');
    await Future<void>.delayed(Duration.zero);
    fakeClient.emit(
      EventType.connected,
      const TikTokEvent(EventType.connected, null, 'room-1'),
    );
    await connecting;

    fakeClient.emit(
      EventType.reconnecting,
      const TikTokEvent(EventType.reconnecting, null, 'room-1'),
    );
    fakeClient.emit(
      EventType.disconnected,
      const TikTokEvent(EventType.disconnected, null, 'room-1'),
    );
    await disconnectedReceived.future.timeout(const Duration(seconds: 1));

    expect(
      states.take(4).toList(),
      [
        LiveConnectionState.connecting,
        LiveConnectionState.connected,
        LiveConnectionState.reconnecting,
        LiveConnectionState.disconnected,
      ],
    );
    expect(endedRooms, isEmpty);

    await connector.disconnect();
    await stateSubscription.cancel();
    await endedSubscription.cancel();
    await connector.dispose();
  });

  test('LIVE-ended event without room identity is rejected safely', () async {
    final fakeClient = _FakeTikTokLiveClient();
    final connector = TikTokLiveConnector(
      clientFactory: (_) => fakeClient,
    );
    final endedRooms = <String>[];
    final errors = <Object>[];
    final errorReceived = Completer<void>();
    final endedSubscription = connector.liveEnded.listen(endedRooms.add);
    final errorSubscription = connector.errors.listen((error) {
      errors.add(error);
      if (!errorReceived.isCompleted) errorReceived.complete();
    });

    final connecting = connector.connect(username: 'test_user');
    await Future<void>.delayed(Duration.zero);
    fakeClient.emit(
      EventType.connected,
      const TikTokEvent(EventType.connected, null, 'room-1'),
    );
    await connecting;

    fakeClient.emit(
      EventType.liveEnded,
      const TikTokEvent(EventType.liveEnded, {'action': 3}, '   '),
    );
    await errorReceived.future.timeout(const Duration(seconds: 1));

    expect(endedRooms, isEmpty);
    expect(errors.single, isA<StateError>());
    expect(fakeClient.disconnectCalled, isTrue);

    await endedSubscription.cancel();
    await errorSubscription.cancel();
    await connector.dispose();
  });

}
