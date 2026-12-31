import 'package:pfp_printer/pfp_printer.dart';
import 'package:test/test.dart';

void main() {
  group('PirateTokGiftPayloadAdapter', () {
    const adapter = PirateTokGiftPayloadAdapter();

    test('maps gift fields and keeps every message ID separate', () {
      final event = adapter.decode(
        roomId: 'room-42',
        data: {
          'giftId': 77,
          'repeatCount': 3,
          'repeatEnd': 0,
          'groupId': 9001,
          'gift': {
            'id': 77,
            'name': 'Rose',
            'type': 1,
            'diamondCount': 1,
          },
          'user': {
            'id': 123,
            'uniqueId': 'viewer_123',
            'nickname': 'Viewer',
          },
        },
        metadata: const TikTokEnvelopeMetadata(
          commonMsgId: '501',
          commonLogId: '502',
          giftLogId: '503',
          orderId: '504',
          responseMessageMsgId: '505',
          pushFrameLogId: '506',
        ),
      );

      expect(event, isNotNull);
      expect(event!.commonMsgId, '501');
      expect(event.commonLogId, '502');
      expect(event.giftLogId, '503');
      expect(event.orderId, '504');
      expect(event.responseMessageMsgId, '505');
      expect(event.pushFrameLogId, '506');
      expect(event.giftId, 77);
      expect(event.giftType, 1);
      expect(event.repeatCount, 3);
      expect(event.groupId, 9001);
      expect(event.senderUserId, '123');
      expect(event.senderUsername, 'viewer_123');
      expect(event.senderDisplayName, 'Viewer');
      expect(event.diamondCountPerUnit, 1);
    });

    test('does not invent common.msgId from another identifier', () {
      final event = adapter.decode(
        roomId: 'room-42',
        data: {
          'giftId': 88,
          'repeatCount': 1,
          'repeatEnd': 1,
          'groupId': 0,
          'gift': {
            'id': 88,
            'name': 'Heart',
            'type': 0,
            'diamondCount': 5,
          },
          'user': {'id': 456},
        },
        metadata: const TikTokEnvelopeMetadata(
          commonMsgId: null,
          commonLogId: '601',
          giftLogId: '602',
          orderId: '603',
          responseMessageMsgId: '604',
          pushFrameLogId: '605',
        ),
      );

      expect(event, isNotNull);
      expect(event!.commonMsgId, isNull);
      expect(event.commonLogId, '601');
      expect(event.giftLogId, '602');
      expect(event.orderId, '603');
      expect(event.responseMessageMsgId, '604');
      expect(event.pushFrameLogId, '605');

      final result = GiftEventProcessor(
        commonMsgIdVerified: true,
      ).prepare(
        event,
        snapshot: GiftProcessorSnapshot(),
      );
      expect(result.status, GiftProcessStatus.messageIdentityMissing);
      expect(result.giftUnits, 0);
    });

    test('rejects malformed gift payloads instead of fabricating defaults', () {
      expect(
        adapter.decode(
          roomId: 'room-42',
          data: {'giftId': 9, 'repeatCount': 1},
          metadata: const TikTokEnvelopeMetadata(commonMsgId: '701'),
        ),
        isNull,
      );

      expect(
        adapter.decode(
          roomId: '   ',
          data: {
            'giftId': 9,
            'gift': {'id': 9, 'type': 0},
          },
          metadata: const TikTokEnvelopeMetadata(commonMsgId: '702'),
        ),
        isNull,
      );
    });
  });
}
