import 'package:pfp_printer/pfp_printer.dart';
import 'package:test/test.dart';

NormalizedGiftEvent gift({
  String roomId = 'room-1',
  String? messageId = '100',
  int giftId = 7,
  int giftType = 0,
  int repeatCount = 1,
  int repeatEnd = 1,
  int? groupId = 0,
  String? senderId = '42',
  String? orderId,
  int? diamondCount = 5,
}) {
  return NormalizedGiftEvent(
    roomId: roomId,
    commonMsgId: messageId,
    orderId: orderId,
    giftId: giftId,
    giftName: 'Test gift',
    giftType: giftType,
    repeatCount: repeatCount,
    repeatEnd: repeatEnd,
    groupId: groupId,
    senderUserId: senderId,
    diamondCountPerUnit: diamondCount,
  );
}

void main() {
  group('GiftEventProcessor', () {
    test('blocks automatic counting until common.msgId is verified', () {
      final processor = GiftEventProcessor(commonMsgIdVerified: false);

      final result = processor.process(gift());

      expect(result.status, GiftProcessStatus.messageIdentityNotVerified);
      expect(result.giftUnits, 0);
    });

    test('does not substitute another ID when common.msgId is absent', () {
      final processor = GiftEventProcessor(commonMsgIdVerified: true);
      final result = processor.process(gift(messageId: null));

      expect(result.status, GiftProcessStatus.messageIdentityMissing);
      expect(result.giftUnits, 0);
    });

    test('accepts distinct non-combo gifts with groupId zero', () {
      final processor = GiftEventProcessor(commonMsgIdVerified: true);

      final first = processor.process(gift(messageId: '101', groupId: 0));
      final second = processor.process(gift(messageId: '102', groupId: 0));

      expect(first.giftUnits, 1);
      expect(second.giftUnits, 1);
      expect(first.accepted, isTrue);
      expect(second.accepted, isTrue);
    });

    test('rejects a duplicate transport message before counting it', () {
      final processor = GiftEventProcessor(commonMsgIdVerified: true);

      final first = processor.process(gift(messageId: '200'));
      final duplicate = processor.process(gift(messageId: '200'));

      expect(first.giftUnits, 1);
      expect(duplicate.status, GiftProcessStatus.duplicateMessage);
      expect(duplicate.giftUnits, 0);
    });

    test('combo 1 to 2 to 2-final produces deltas 1, 1, 0', () {
      final processor = GiftEventProcessor(commonMsgIdVerified: true);

      final first = processor.process(gift(
        messageId: '301',
        giftType: 1,
        groupId: 900,
        repeatCount: 1,
        repeatEnd: 0,
      ));
      final second = processor.process(gift(
        messageId: '302',
        giftType: 1,
        groupId: 900,
        repeatCount: 2,
        repeatEnd: 0,
      ));
      final finalUpdate = processor.process(gift(
        messageId: '303',
        giftType: 1,
        groupId: 900,
        repeatCount: 2,
        repeatEnd: 1,
      ));

      expect(first.giftUnits, 1);
      expect(second.giftUnits, 1);
      expect(finalUpdate.status, GiftProcessStatus.noNewGiftUnits);
      expect(finalUpdate.giftUnits, 0);
      expect(second.sourceDiamondUnits, 5);
    });

    test('same orderId does not suppress valid combo progress updates', () {
      final processor = GiftEventProcessor(commonMsgIdVerified: true);

      final first = processor.process(gift(
        messageId: '401',
        giftType: 1,
        groupId: 901,
        repeatCount: 1,
        repeatEnd: 0,
        orderId: 'order-x',
      ));
      final second = processor.process(gift(
        messageId: '402',
        giftType: 1,
        groupId: 901,
        repeatCount: 3,
        repeatEnd: 0,
        orderId: 'order-x',
      ));

      expect(first.giftUnits, 1);
      expect(second.giftUnits, 2);
    });

    test('a replayed final update stays finalized after snapshot restore', () {
      final firstProcessor = GiftEventProcessor(commonMsgIdVerified: true);
      firstProcessor.process(gift(
        messageId: '501',
        giftType: 1,
        groupId: 902,
        repeatCount: 2,
        repeatEnd: 1,
      ));

      final restored = GiftEventProcessor(
        commonMsgIdVerified: true,
        snapshot: GiftProcessorSnapshot.fromJson(
          firstProcessor.exportSnapshot().toJson(),
        ),
      );

      final replay = restored.process(gift(
        messageId: '502',
        giftType: 1,
        groupId: 902,
        repeatCount: 2,
        repeatEnd: 1,
      ));

      expect(replay.status, GiftProcessStatus.comboAlreadyFinalized);
      expect(replay.giftUnits, 0);
    });

    test('keeps message and combo state isolated by room', () {
      final processor = GiftEventProcessor(commonMsgIdVerified: true);

      final first = processor.process(gift(
        roomId: 'room-a',
        messageId: '600',
        giftType: 1,
        groupId: 903,
        repeatCount: 2,
        repeatEnd: 0,
      ));
      final second = processor.process(gift(
        roomId: 'room-b',
        messageId: '600',
        giftType: 1,
        groupId: 903,
        repeatCount: 2,
        repeatEnd: 0,
      ));

      expect(first.giftUnits, 2);
      expect(second.giftUnits, 2);
    });

    test('does not turn a regressing combo count into negative output', () {
      final processor = GiftEventProcessor(commonMsgIdVerified: true);
      processor.process(gift(
        messageId: '701',
        giftType: 1,
        groupId: 904,
        repeatCount: 3,
        repeatEnd: 0,
      ));

      final regressed = processor.process(gift(
        messageId: '702',
        giftType: 1,
        groupId: 904,
        repeatCount: 2,
        repeatEnd: 0,
      ));

      expect(regressed.status, GiftProcessStatus.comboCountRegressed);
      expect(regressed.giftUnits, 0);
    });

    test('rejects combo messages without a usable streak identity', () {
      final processor = GiftEventProcessor(commonMsgIdVerified: true);
      final result = processor.process(gift(
        messageId: '800',
        giftType: 1,
        groupId: 0,
        repeatCount: 1,
      ));

      expect(result.status, GiftProcessStatus.invalidComboIdentity);
      expect(result.giftUnits, 0);
    });

    test('clearRoom removes only the selected room state', () {
      final processor = GiftEventProcessor(commonMsgIdVerified: true);
      processor.process(gift(roomId: 'room-a', messageId: '901'));
      processor.process(gift(roomId: 'room-b', messageId: '901'));

      processor.clearRoom('room-a');
      final remainingRoomMessage = processor.process(
        gift(roomId: 'room-b', messageId: '901'),
      );
      final clearedRoomMessage = processor.process(
        gift(roomId: 'room-a', messageId: '901'),
      );

      expect(remainingRoomMessage.status, GiftProcessStatus.duplicateMessage);
      expect(clearedRoomMessage.giftUnits, 1);
    });
  });
}
