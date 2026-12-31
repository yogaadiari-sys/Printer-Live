import 'package:pfp_printer/pfp_printer.dart';
import 'package:test/test.dart';

import '../../tool/live_observer.dart';

NormalizedGiftEvent _gift({
  String roomId = 'room_private_1',
  String? commonMsgId = 'message_private_1',
  String? commonLogId = 'common_log_private',
  String? giftLogId = 'gift_log_private',
  String? orderId = 'order_private',
  String? responseMessageMsgId = 'response_private',
  String? pushFrameLogId = 'frame_private',
  int giftId = 7,
  String giftName = 'Rose',
  int giftType = 1,
  int repeatCount = 1,
  int repeatEnd = 0,
  int? groupId = 91,
  String? senderUserId = 'viewer_private_123',
  String? senderUsername = 'viewer_username_private',
  String? senderDisplayName = 'Viewer Display Private',
  int? diamondCountPerUnit = 1,
}) {
  return NormalizedGiftEvent(
    roomId: roomId,
    commonMsgId: commonMsgId,
    commonLogId: commonLogId,
    giftLogId: giftLogId,
    orderId: orderId,
    responseMessageMsgId: responseMessageMsgId,
    pushFrameLogId: pushFrameLogId,
    giftId: giftId,
    giftName: giftName,
    giftType: giftType,
    repeatCount: repeatCount,
    repeatEnd: repeatEnd,
    groupId: groupId,
    senderUserId: senderUserId,
    senderUsername: senderUsername,
    senderDisplayName: senderDisplayName,
    diamondCountPerUnit: diamondCountPerUnit,
  );
}

void main() {
  test('fingerprints are stable in one session and differ across secrets', () {
    final first = SessionFingerprinter(List<int>.filled(32, 7));
    final second = SessionFingerprinter(List<int>.filled(32, 8));
    final tag = first.tag('sender', 'viewer-private');

    expect(first.tag('sender', 'viewer-private'), tag);
    expect(second.tag('sender', 'viewer-private'), isNot(tag));
    expect(first.tag('gift', 'same'), isNot(first.tag('sender', 'same')));
  });

  test(
    'catalog parsing preserves ID and source value; duplicate IDs ambiguous',
    () {
    final result = GiftCatalogResult.parse('''
      {"status_code":0,"data":{"gifts":[
        {"id":7,"name":"Rose","diamond_count":1},
        {"id":8,"name":"Heart","diamondCount":5}
      ]}}
    ''');
    final duplicate = GiftCatalogResult.parse('''
      {"data":{"gifts":[
        {"id":7,"name":"Rose","diamond_count":1},
        {"id":7,"name":"Variant","diamond_count":2}
      ]}}
    ''');

    expect(result.status, GiftCatalogStatus.available);
    expect(result.items[7]!.single.diamondCount, 1);
    expect(result.items[8]!.single.diamondCount, 5);
    expect(duplicate.items[7], hasLength(2));
    expect(
      GiftCatalogResult.parse('not-json').status,
      GiftCatalogStatus.malformed,
    );
    expect(
      GiftCatalogResult.parse(
        '{"status_code":1001,"data":{"gifts":[]}}',
      ).status,
      GiftCatalogStatus.rejected,
    );
  });

  test(
    'observer fingerprints sender and message IDs, never writes raw IDs',
    () {
    final lines = <String>[];
    final observer = LiveSessionObserver(
      fingerprinter: SessionFingerprinter(List<int>.filled(32, 2)),
      write: lines.add,
    );

    observer.observeGift(_gift(giftType: 0, groupId: 0, repeatEnd: 1));
    observer.writeSummary(
      catalog: GiftCatalogResult(status: GiftCatalogStatus.unavailable),
    );
    final report = lines.join('\n');

    expect(report, contains('giftId=7'));
    expect(report, contains('commonMsgId='));
    expect(report, isNot(contains('room_private_1')));
    expect(report, isNot(contains('message_private_1')));
    expect(report, isNot(contains('viewer_private_123')));
    expect(report, isNot(contains('viewer_username_private')));
    expect(report, isNot(contains('Viewer Display Private')));
    expect(report, isNot(contains('common_log_private')));
    expect(report, contains('commonMsgIdVerified: false'));
    expect(report, contains('Harga Coins BELUM TERVERIFIKASI'));
  });

  test(
    'observer describes combo progress, final event, and reuse only as candidate',
    () {
    final lines = <String>[];
    final observer = LiveSessionObserver(
      fingerprinter: SessionFingerprinter(List<int>.filled(32, 3)),
      write: lines.add,
    );

    observer.observeGift(_gift(commonMsgId: 'msg-1', repeatCount: 1));
    observer.observeGift(_gift(commonMsgId: 'msg-2', repeatCount: 2));
    observer.observeGift(
      _gift(commonMsgId: 'msg-3', repeatCount: 2, repeatEnd: 1),
    );
    observer.observeGift(
      _gift(commonMsgId: 'msg-4', repeatCount: 1, repeatEnd: 0),
    );
    observer.writeSummary(
      catalog: GiftCatalogResult(status: GiftCatalogStatus.unavailable),
    );
    final report = lines.join('\n');

    expect(report, contains('pembaruan-delta-1'));
    expect(report, contains('pembaruan-delta-0-final'));
    expect(report, contains('kandidat-groupId-reuse'));
    expect(report, contains('kandidat-groupId-reuse=1'));
    expect(report, contains('BELUM TERVERIFIKASI'));
  });

  test(
    'observer identifies repeated message with unchanged and changed shape',
    () {
    final lines = <String>[];
    final observer = LiveSessionObserver(
      fingerprinter: SessionFingerprinter(List<int>.filled(32, 4)),
      write: lines.add,
    );

    observer.observeGift(_gift(commonMsgId: 'repeated', repeatCount: 1));
    observer.observeGift(_gift(commonMsgId: 'repeated', repeatCount: 1));
    observer.observeGift(_gift(commonMsgId: 'repeated', repeatCount: 2));
    observer.writeSummary(
      catalog: GiftCatalogResult(status: GiftCatalogStatus.unavailable),
    );

    expect(observer.sameMessageSameShape, 1);
    expect(observer.sameMessageDifferentShape, 1);
    expect(
      lines.join('\n'),
      contains('Fingerprint berulang bukan bukti pasti retransmisi'),
    );
  });

  test(
    'activity observer counts Free events without accepting private text',
    () {
    final lines = <String>[];
    final observer = LiveSessionObserver(
      fingerprinter: SessionFingerprinter(List<int>.filled(32, 5)),
      write: lines.add,
    );

    observer.observeActivity(
      const NormalizedLiveActivityEvent(
        roomId: 'room-private',
        kind: LiveActivityKind.comment,
        hasActor: true,
        hasContent: true,
      ),
    );
    observer.observeActivity(
      const NormalizedLiveActivityEvent(
        roomId: 'room-private',
        kind: LiveActivityKind.like,
        hasActor: true,
        hasContent: false,
        likeCount: 4,
        likeTotal: 20,
      ),
    );

    expect(observer.activityCounts['comment'], 1);
    expect(observer.activityCounts['like'], 1);
    expect(observer.commentsWithText, 1);
    expect(observer.likeCountSum, 4);
    expect(observer.latestLikeTotal, 20);
    expect(lines.join('\n'), isNot(contains('room-private')));
  });
}
