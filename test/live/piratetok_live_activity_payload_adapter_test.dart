import 'package:pfp_printer/pfp_printer.dart';
import 'package:piratetok_live/piratetok_live.dart';
import 'package:test/test.dart';

void main() {
  group('PirateTokLiveActivityPayloadAdapter', () {
    const adapter = PirateTokLiveActivityPayloadAdapter();

    test('maps Follow, Share, Like, Comment, and Join', () {
      final cases = <(String, LiveActivityKind)>[
        (EventType.follow, LiveActivityKind.follow),
        (EventType.share, LiveActivityKind.share),
        (EventType.like, LiveActivityKind.like),
        (EventType.chat, LiveActivityKind.comment),
        (EventType.join, LiveActivityKind.join),
      ];

      for (final (eventType, expectedKind) in cases) {
        final event = adapter.decode(
          eventType: eventType,
          roomId: 'room-42',
          data: {
            'user': {'id': 123, 'nickname': 'PRIVATE DISPLAY NAME'},
            'content': 'PRIVATE COMMENT TEXT',
            'count': 7,
            'total': 30,
            'responseMessageMsgId': 401,
            'pushFrameLogId': 402,
          },
        );

        expect(event, isNotNull);
        expect(event!.kind, expectedKind);
        expect(event.roomId, 'room-42');
        expect(event.hasActor, isTrue);
        expect(event.viewerSessionHash, isNotNull);
        expect(event.viewerSessionHash, isNot('123'));
        expect(event.responseMessageMsgId, '401');
        expect(event.pushFrameLogId, '402');
        expect(event.toString(), isNot(contains('PRIVATE')));
      }
    });

    test('Like carries only reported counters', () {
      final event = adapter.decode(
        eventType: EventType.like,
        roomId: 'room-42',
        data: {
          'count': 5,
          'total': 100,
          'user': {'id': 77},
        },
      );

      expect(event, isNotNull);
      expect(event!.kind, LiveActivityKind.like);
      expect(event.likeCount, 5);
      expect(event.likeTotal, 100);
      expect(event.hasContent, isFalse);
    });

    test('viewer identity hash is stable inside a room and scoped by room', () {
      final first = adapter.decode(
        eventType: EventType.follow,
        roomId: 'room-42',
        data: const {
          'user': {'id': 987654321}
        },
      );
      final repeated = adapter.decode(
        eventType: EventType.follow,
        roomId: 'room-42',
        data: const {
          'user': {'id': 987654321}
        },
      );
      final anotherRoom = adapter.decode(
        eventType: EventType.follow,
        roomId: 'room-43',
        data: const {
          'user': {'id': 987654321}
        },
      );

      expect(first!.viewerSessionHash, repeated!.viewerSessionHash);
      expect(first.viewerSessionHash, isNot(anotherRoom!.viewerSessionHash));
      expect(first.viewerSessionHash, isNot('987654321'));
    });

    test('Comment exposes content presence but discards its text', () {
      final event = adapter.decode(
        eventType: EventType.chat,
        roomId: 'room-42',
        data: {
          'content': 'DO NOT KEEP THIS COMMENT',
          'user': {'id': 99, 'nickname': 'DO NOT KEEP THIS NAME'},
        },
      );

      expect(event, isNotNull);
      expect(event!.kind, LiveActivityKind.comment);
      expect(event.hasContent, isTrue);
      expect(event.hasActor, isTrue);
      expect(event.toString(), isNot(contains('DO NOT KEEP')));
    });

    test('does not normalize unknown event types or blank rooms', () {
      expect(
        adapter.decode(
          eventType: 'unknown',
          roomId: 'room-42',
          data: const {},
        ),
        isNull,
      );
      expect(
        adapter.decode(
          eventType: EventType.follow,
          roomId: ' ',
          data: const {},
        ),
        isNull,
      );
    });

    test('does not expose Like counters for other activity types', () {
      final event = adapter.decode(
        eventType: EventType.follow,
        roomId: 'room-42',
        data: const {'count': 8, 'total': 10},
      );

      expect(event, isNotNull);
      expect(event!.likeCount, isNull);
      expect(event.likeTotal, isNull);
    });
  });
}
