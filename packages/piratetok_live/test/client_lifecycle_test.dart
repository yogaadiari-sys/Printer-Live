import 'dart:async';

import 'package:piratetok_live/src/client.dart';
import 'package:piratetok_live/src/http/api.dart';
import 'package:test/test.dart';

void main() {
  test('disconnect during room lookup prevents reconnect from starting',
      () async {
    final roomLookup = Completer<RoomIdResult>();
    final events = <String>[];
    final client = TikTokLiveClient(
      'test_user',
      roomResolver: (_) => roomLookup.future,
    );

    client.on('connected', (_) => events.add('connected'));
    client.on('disconnected', (_) => events.add('disconnected'));

    final connecting = client.connect();
    client.disconnect();
    roomLookup.complete(const RoomIdResult('12345', '67890'));

    expect(await connecting, '12345');
    expect(events, ['disconnected']);
  });
}
