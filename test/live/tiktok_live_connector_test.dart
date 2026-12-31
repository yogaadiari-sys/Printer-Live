import 'dart:async';

import 'package:pfp_printer/pfp_printer.dart';
import 'package:piratetok_live/piratetok_live.dart';
import 'package:test/test.dart';

class _FakeTikTokLiveClient extends TikTokLiveClient {
  _FakeTikTokLiveClient() : super('test_user');

  final _connectCompleter = Completer<String>();
  bool disconnectCalled = false;

  @override
  Future<String> connect() => _connectCompleter.future;

  @override
  void disconnect() {
    disconnectCalled = true;
    if (!_connectCompleter.isCompleted) {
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
    final statesReceived = Completer<void>();
    final subscription = connector.connectionStates.listen((state) {
      states.add(state);
      if (states.length == 2 && !statesReceived.isCompleted) {
        statesReceived.complete();
      }
    });

    final connecting = connector.connect(username: 'test_user');
    await Future<void>.delayed(Duration.zero);
    await connector.disconnect();
    await connecting;
    await statesReceived.future.timeout(const Duration(seconds: 1));

    expect(fakeClient.disconnectCalled, isTrue);
    expect(
      states,
      [LiveConnectionState.connecting, LiveConnectionState.disconnected],
    );

    await subscription.cancel();
    await connector.dispose();
  });
}
