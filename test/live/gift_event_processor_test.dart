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
  group('GiftEventProcessor pure transition', () {
    const processorBlocked = GiftEventProcessor(
      commonMsgIdVerified: false,
    );
    const processor = GiftEventProcessor(commonMsgIdVerified: true);

    test('blocks all gift counting until common.msgId is verified', () {
      final plan = processorBlocked.prepare(
        gift(),
        snapshot: GiftProcessorSnapshot(),
      );

      expect(plan.status, GiftProcessStatus.messageIdentityNotVerified);
      expect(plan.giftUnits, 0);
      expect(plan.shouldPersistMessage, isFalse);
    });

    test('does not substitute another ID when common.msgId is absent', () {
      final plan = processor.prepare(
        gift(messageId: null),
        snapshot: GiftProcessorSnapshot(),
      );

      expect(plan.status, GiftProcessStatus.messageIdentityMissing);
      expect(plan.giftUnits, 0);
      expect(plan.shouldPersistMessage, isFalse);
    });

    test('accepts distinct non-combo gifts with groupId zero', () {
      final first = processor.prepare(
        gift(messageId: '101', groupId: 0),
        snapshot: GiftProcessorSnapshot(),
      );
      final second = processor.prepare(
        gift(messageId: '102', groupId: 0),
        snapshot: GiftProcessorSnapshot(),
      );

      expect(first.giftUnits, 1);
      expect(second.giftUnits, 1);
      expect(first.status, GiftProcessStatus.accepted);
      expect(second.status, GiftProcessStatus.accepted);
      expect(first.messageKey, isNot(second.messageKey));
    });

    test('combo 1 to 2 to 2-final produces deltas 1, 1, 0', () {
      var snapshot = GiftProcessorSnapshot();

      final first = processor.prepare(
        gift(
          messageId: '301',
          giftType: 1,
          groupId: 900,
          repeatCount: 1,
          repeatEnd: 0,
        ),
        snapshot: snapshot,
      );
      snapshot = first.nextSnapshot;

      final second = processor.prepare(
        gift(
          messageId: '302',
          giftType: 1,
          groupId: 900,
          repeatCount: 2,
          repeatEnd: 0,
        ),
        snapshot: snapshot,
      );
      snapshot = second.nextSnapshot;

      final finalUpdate = processor.prepare(
        gift(
          messageId: '303',
          giftType: 1,
          groupId: 900,
          repeatCount: 2,
          repeatEnd: 1,
        ),
        snapshot: snapshot,
      );

      expect(first.giftUnits, 1);
      expect(first.firstUnitOrdinal, 1);
      expect(second.giftUnits, 1);
      expect(second.firstUnitOrdinal, 2);
      expect(finalUpdate.status, GiftProcessStatus.noNewGiftUnits);
      expect(finalUpdate.giftUnits, 0);
      expect(
          finalUpdate.nextSnapshot.comboProgress.values.single.isFinal, isTrue);
      expect(second.sourceDiamondUnits, 5);
    });

    test('same orderId does not suppress distinct combo progress messages', () {
      final snapshot = GiftProcessorSnapshot();
      final first = processor.prepare(
        gift(
          messageId: '401',
          giftType: 1,
          groupId: 901,
          repeatCount: 1,
          repeatEnd: 0,
          orderId: 'order-x',
        ),
        snapshot: snapshot,
      );
      final second = processor.prepare(
        gift(
          messageId: '402',
          giftType: 1,
          groupId: 901,
          repeatCount: 3,
          repeatEnd: 0,
          orderId: 'order-x',
        ),
        snapshot: first.nextSnapshot,
      );

      expect(first.giftUnits, 1);
      expect(second.giftUnits, 2);
      expect(second.firstUnitOrdinal, 2);
    });

    test('a replay after a final combo is held instead of guessed as reuse',
        () {
      final first = processor.prepare(
        gift(
          messageId: '501',
          giftType: 1,
          groupId: 902,
          repeatCount: 2,
          repeatEnd: 1,
        ),
        snapshot: GiftProcessorSnapshot(),
      );
      final replay = processor.prepare(
        gift(
          messageId: '502',
          giftType: 1,
          groupId: 902,
          repeatCount: 2,
          repeatEnd: 1,
        ),
        snapshot: first.nextSnapshot,
      );

      expect(replay.status, GiftProcessStatus.comboAlreadyFinalized);
      expect(replay.giftUnits, 0);
      expect(replay.shouldPersistMessage, isTrue);
    });

    test('keeps message and combo identity isolated by room', () {
      final first = processor.prepare(
        gift(
          roomId: 'room-a',
          messageId: '600',
          giftType: 1,
          groupId: 903,
          repeatCount: 2,
          repeatEnd: 0,
        ),
        snapshot: GiftProcessorSnapshot(),
      );
      final second = processor.prepare(
        gift(
          roomId: 'room-b',
          messageId: '600',
          giftType: 1,
          groupId: 903,
          repeatCount: 2,
          repeatEnd: 0,
        ),
        snapshot: first.nextSnapshot,
      );

      expect(second.giftUnits, 2);
      expect(second.nextSnapshot.comboProgress.length, 2);
    });

    test('does not turn a regressing combo count into negative output', () {
      final first = processor.prepare(
        gift(
          messageId: '701',
          giftType: 1,
          groupId: 904,
          repeatCount: 3,
          repeatEnd: 0,
        ),
        snapshot: GiftProcessorSnapshot(),
      );
      final regressed = processor.prepare(
        gift(
          messageId: '702',
          giftType: 1,
          groupId: 904,
          repeatCount: 2,
          repeatEnd: 0,
        ),
        snapshot: first.nextSnapshot,
      );

      expect(regressed.status, GiftProcessStatus.comboCountRegressed);
      expect(regressed.giftUnits, 0);
      expect(
        regressed.nextSnapshot.comboProgress.values.single.lastRepeatCount,
        3,
      );
    });

    test('rejects combo messages without a usable streak identity', () {
      final plan = processor.prepare(
        gift(
          messageId: '800',
          giftType: 1,
          groupId: 0,
          repeatCount: 1,
        ),
        snapshot: GiftProcessorSnapshot(),
      );

      expect(plan.status, GiftProcessStatus.invalidComboIdentity);
      expect(plan.giftUnits, 0);
    });

    test('builds unambiguous keys without substituting any other ID', () {
      final key = GiftEventProcessor.createMessageKey('room|a', 'id|b');
      expect(key, '6:room|a:4:id|b');
      expect(
        key,
        isNot(GiftEventProcessor.createMessageKey('room', 'a:4:id|b')),
      );
    });
  });
}
