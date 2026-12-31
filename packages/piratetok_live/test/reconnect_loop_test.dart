import 'dart:async';

import 'package:piratetok_live/src/events/types.dart';
import 'package:piratetok_live/src/reconnect.dart';
import 'package:test/test.dart';

void main() {
  test('reconnect loop emits retry state then one terminal disconnect', () async {
    final stop = Completer<void>();
    final events = <TikTokEvent>[];
    final delays = <Duration>[];
    var freshCalls = 0;
    var runCalls = 0;

    await runReconnectLoop(
      roomId: 'room-123',
      maxRetries: 1,
      fresh: () async {
        freshCalls++;
        return (ttwid: 'test-ttwid', ua: 'test-user-agent');
      },
      run: (_) async {
        runCalls++;
        return SessionExit.errored;
      },
      delay: (duration) async {
        delays.add(duration);
      },
      emit: events.add,
      stop: stop,
    );

    expect(freshCalls, 2);
    expect(runCalls, 2);
    expect(delays, [const Duration(seconds: 2)]);
    expect(
      events.map((event) => event.type).toList(),
      [EventType.reconnecting, EventType.disconnected],
    );
    expect(events.first.data!['attempt'], 1);
    expect(events.last.data, isNull);
    expect(events.last.roomId, 'room-123');
  });

  test('healthy session resets consecutive reconnect failures', () {
    final budget = ReconnectBudget(3);

    expect(budget.record(AttemptEnd.failed).attempt, 1);
    expect(budget.record(AttemptEnd.failed).attempt, 2);
    expect(budget.record(AttemptEnd.healthy).attempt, 1);
    expect(budget.record(AttemptEnd.failed).attempt, 2);
  });

  test('session lifetime boundary controls retry classification', () {
    final shortSession = judge(
      SessionExit.errored,
      const Duration(seconds: 29),
    );
    final healthySessionResult = judge(
      SessionExit.errored,
      const Duration(seconds: 30),
    );

    expect(shortSession.end, AttemptEnd.failed);
    expect(shortSession.rotate, isTrue);
    expect(healthySessionResult.end, AttemptEnd.healthy);
    expect(healthySessionResult.rotate, isFalse);
  });
}
