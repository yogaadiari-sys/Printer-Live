import 'dart:async';

import 'package:pfp_printer/pfp_printer.dart';
import 'package:piratetok_live/piratetok_live.dart';
import 'package:test/test.dart';

class _FakeTikTokLiveClient extends TikTokLiveClient {
  _FakeTikTokLiveClient() : super('test_user');

  final _connectCompleter = Completer<String>();
  final _listeners = <String, List<void Function(TikTokEvent)>>{};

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
  test(
    'one connector exposes privacy-minimized Free activity streams',
    () async {
      final fakeClient = _FakeTikTokLiveClient();
      final connector = TikTokLiveConnector(
        clientFactory: (_) => fakeClient,
      );
      final events = <NormalizedLiveActivityEvent>[];
      final received = Completer<void>();
      final subscription = connector.activityEvents.listen((event) {
        events.add(event);
        if (events.length == 5 && !received.isCompleted) {
          received.complete();
        }
      });

      final connecting = connector.connect(username: 'test_user');
      await Future<void>.delayed(Duration.zero);
      fakeClient.emit(
        EventType.connected,
        const TikTokEvent(EventType.connected, null, 'room-1'),
      );
      await connecting;

      fakeClient.emit(
        EventType.follow,
        TikTokEvent(
          EventType.follow,
          {
            'user': {'id': 11, 'nickname': 'PRIVATE NAME'},
            'action': 1
          },
          'room-1',
        ),
      );
      fakeClient.emit(
        EventType.share,
        TikTokEvent(
          EventType.share,
          {
            'user': {'id': 12, 'nickname': 'PRIVATE NAME'},
            'action': 2
          },
          'room-1',
        ),
      );
      fakeClient.emit(
        EventType.like,
        TikTokEvent(
          EventType.like,
          {
            'user': {'id': 13},
            'count': 4,
            'total': 20
          },
          'room-1',
        ),
      );
      fakeClient.emit(
        EventType.chat,
        TikTokEvent(
          EventType.chat,
          {
            'user': {'id': 14, 'nickname': 'PRIVATE NAME'},
            'content': 'PRIVATE COMMENT TEXT',
          },
          'room-1',
        ),
      );
      fakeClient.emit(
        EventType.join,
        TikTokEvent(
          EventType.join,
          {
            'user': {'id': 15},
            'action': 1
          },
          'room-1',
        ),
      );

      await received.future.timeout(const Duration(seconds: 1));

      expect(
        events.map((event) => event.kind).toList(),
        [
          LiveActivityKind.follow,
          LiveActivityKind.share,
          LiveActivityKind.like,
          LiveActivityKind.comment,
          LiveActivityKind.join,
        ],
      );
      expect(events[2].likeCount, 4);
      expect(events[2].likeTotal, 20);
      expect(events[3].hasContent, isTrue);
      expect(events[3].toString(), isNot(contains('PRIVATE COMMENT')));
      expect(events.every((event) => event.hasActor), isTrue);

      await connector.disconnect();
      await subscription.cancel();
      await connector.dispose();
    },
  );
}
