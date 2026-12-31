import 'package:piratetok_live/src/events/router.dart';
import 'package:piratetok_live/src/proto/codec.dart';
import 'package:test/test.dart';

void main() {
  test('gift decode preserves protobuf identifiers separately', () {
    final common = protoWrite((writer) {
      writer.writeVarintField(2, 101);
      writer.writeStringField(12, 'common-log-102');
    });

    final gift = protoWrite((writer) {
      writer.writeVarintField(5, 77);
      writer.writeVarintField(11, 1);
      writer.writeVarintField(12, 2);
      writer.writeStringField(16, 'Rose');
    });

    final payload = protoWrite((writer) {
      writer.writeMessageField(1, common);
      writer.writeVarintField(2, 77);
      writer.writeVarintField(5, 2);
      writer.writeVarintField(9, 0);
      writer.writeVarintField(11, 9001);
      writer.writeStringField(16, 'gift-log-103');
      writer.writeMessageField(15, gift);
      writer.writeStringField(28, 'order-104');
    });

    final events = decode(
      'WebcastGiftMessage',
      payload,
      'room-42',
      responseMessageMsgId: 201,
      pushFrameLogId: 202,
    );

    expect(events, hasLength(1));
    final data = events.single.data!;
    expect(data['commonMsgId'], 101);
    expect(data['commonLogId'], 'common-log-102');
    expect(data['giftLogId'], 'gift-log-103');
    expect(data['orderId'], 'order-104');
    expect(data['responseMessageMsgId'], 201);
    expect(data['pushFrameLogId'], 202);
    expect(data['giftId'], 77);
    expect(data['repeatCount'], 2);
    expect(data['groupId'], 9001);
  });

  test('combo final flag is preserved from protobuf to gift payload', () {
    final gift = protoWrite((writer) {
      writer.writeVarintField(5, 77);
      writer.writeVarintField(11, 1);
      writer.writeVarintField(12, 1);
      writer.writeStringField(16, 'Rose');
    });
    final payload = protoWrite((writer) {
      writer.writeVarintField(2, 77);
      writer.writeVarintField(5, 4);
      writer.writeVarintField(9, 1);
      writer.writeVarintField(11, 9001);
      writer.writeMessageField(15, gift);
    });

    final events = decode('WebcastGiftMessage', payload, 'room-42');

    expect(events, hasLength(1));
    expect(events.single.data!['repeatCount'], 4);
    expect(events.single.data!['repeatEnd'], 1);
    expect(events.single.data!['isStreakOver'], isTrue);
    expect(events.single.data!['groupId'], 9001);
  });

}
