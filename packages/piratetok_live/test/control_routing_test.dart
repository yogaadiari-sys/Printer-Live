import 'package:piratetok_live/src/events/router.dart';
import 'package:piratetok_live/src/events/types.dart';
import 'package:piratetok_live/src/proto/codec.dart';
import 'package:test/test.dart';

void main() {
  test('control action 3 is routed as an explicit LIVE-ended event', () {
    final payload = protoWrite((writer) {
      writer.writeVarintField(2, 3);
    });

    final events = decode('WebcastControlMessage', payload, 'room-42');

    expect(
      events.map((event) => event.type).toList(),
      [EventType.control, EventType.liveEnded],
    );
    expect(events.first.data!['action'], 3);
    expect(events.last.roomId, 'room-42');
  });

  test('other control actions do not signal that LIVE has ended', () {
    final payload = protoWrite((writer) {
      writer.writeVarintField(2, 2);
    });

    final events = decode('WebcastControlMessage', payload, 'room-42');

    expect(events.map((event) => event.type), [EventType.control]);
  });
}
