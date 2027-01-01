import 'dart:io';
import 'dart:math';

import 'package:pfp_printer/pfp_printer.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:test/test.dart';

NormalizedGiftEvent comboEvent({
  required String messageId,
  required int repeatCount,
  int repeatEnd = 0,
  String roomId = 'room-transaction',
}) {
  return NormalizedGiftEvent(
    roomId: roomId,
    commonMsgId: messageId,
    commonLogId: 'common-log-$messageId',
    giftLogId: 'gift-log-$messageId',
    orderId: 'same-order',
    responseMessageMsgId: 'response-message-$messageId',
    pushFrameLogId: 'push-frame-$messageId',
    giftId: 77,
    giftName: 'Rose',
    giftType: 1,
    repeatCount: repeatCount,
    repeatEnd: repeatEnd,
    groupId: 910,
    senderUserId: 'viewer-1',
    diamondCountPerUnit: 1,
  );
}

class DuplicateUnitJobFactory extends PrintJobFactory {
  @override
  List<PrintJob> createJobs(
    NormalizedGiftEvent event,
    GiftProcessingPlan plan, {
    required int createdAtMs,
  }) {
    final jobs = super.createJobs(
      event,
      plan,
      createdAtMs: createdAtMs,
    );
    if (jobs.length < 2) {
      throw StateError('Test requires at least two generated gift units.');
    }
    // The second insert collides with the first, after a partial job write.
    return [jobs.first, jobs.first];
  }
}

class FailOnSecondPrintJobFactory extends PrintJobFactory {
  var calls = 0;

  @override
  List<PrintJob> createJobs(
    NormalizedGiftEvent event,
    GiftProcessingPlan plan, {
    required int createdAtMs,
  }) {
    calls++;
    if (calls == 2) {
      throw StateError('Forced failure after message and combo writes.');
    }
    return super.createJobs(
      event,
      plan,
      createdAtMs: createdAtMs,
    );
  }
}

void main() {
  late Directory directory;
  late String databasePath;
  late SqliteGiftEventStore store;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('pfp-store-test-');
    databasePath = directory.path + '/events.db';
    store = await SqliteGiftEventStore.open(
      databaseFactory: databaseFactoryFfi,
      path: databasePath,
    );
  });

  tearDown(() async {
    await store.close();
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  test('persists message, combo, and unit jobs atomically across restart',
      () async {
    final coordinator = await GiftEventCoordinator.open(
      store: store,
      commonMsgIdVerified: true,
      jobFactory: PrintJobFactory(random: Random(2)),
    );

    final first = await coordinator.accept(
      comboEvent(messageId: 'msg-1', repeatCount: 1),
    );
    expect(first.persisted, isTrue);
    expect(first.createdJobs, hasLength(1));
    expect(first.createdJobs.single.unitOrdinal, 1);
    expect(first.createdJobs.single.queueSequence, 1);
    expect(first.createdJobs.single.status, PrintJobStatus.awaitingCoinPrice);

    await store.close();
    store = await SqliteGiftEventStore.open(
      databaseFactory: databaseFactoryFfi,
      path: databasePath,
    );
    final afterRestart = await GiftEventCoordinator.open(
      store: store,
      commonMsgIdVerified: true,
      jobFactory: PrintJobFactory(random: Random(2)),
    );

    final replay = await afterRestart.accept(
      comboEvent(messageId: 'msg-1', repeatCount: 1),
    );
    expect(replay.duplicate, isTrue);
    expect(replay.createdJobs, isEmpty);

    final continuation = await afterRestart.accept(
      comboEvent(messageId: 'msg-2', repeatCount: 3),
    );
    expect(continuation.giftUnits, 2);
    expect(continuation.createdJobs, hasLength(2));
    expect(
      continuation.createdJobs.map((job) => job.unitOrdinal),
      [2, 3],
    );
    expect(await store.getPrintJobs(), hasLength(3));
    final restoredJobs = await store.getPrintJobs();
    expect(
      restoredJobs.map((job) => job.queueSequence),
      [1, 2, 3],
    );
    final restoredFirst = restoredJobs.first;
    expect(restoredFirst.commonMsgId, 'msg-1');
    expect(restoredFirst.commonLogId, 'common-log-msg-1');
    expect(restoredFirst.giftLogId, 'gift-log-msg-1');
    expect(restoredFirst.orderId, 'same-order');
    expect(restoredFirst.responseMessageMsgId, 'response-message-msg-1');
    expect(restoredFirst.pushFrameLogId, 'push-frame-msg-1');
    expect(restoredFirst.queueSequence, 1);
    expect(
      (await store.loadSnapshot()).comboProgress.values.single.lastRepeatCount,
      3,
    );
  });

  test(
    'rolls back message, combo, and memory after a later job creation fails',
    () async {
      final factory = FailOnSecondPrintJobFactory();
      final coordinator = await GiftEventCoordinator.open(
        store: store,
        commonMsgIdVerified: true,
        jobFactory: factory,
      );

      final first = await coordinator.accept(
        comboEvent(messageId: 'first-committed', repeatCount: 1),
      );
      expect(first.persisted, isTrue);
      expect(
        coordinator.snapshot.comboProgress.values.single.lastRepeatCount,
        1,
      );

      final failedEvent = comboEvent(
        messageId: 'retry-after-failure',
        repeatCount: 2,
      );
      await expectLater(
        coordinator.accept(failedEvent),
        throwsA(isA<StateError>()),
      );

      expect(
        coordinator.snapshot.comboProgress.values.single.lastRepeatCount,
        1,
      );
      expect(
        await store.hasProcessedMessage(
          'room-transaction',
          'retry-after-failure',
        ),
        isFalse,
      );
      expect(
        (await store.loadSnapshot())
            .comboProgress
            .values
            .single
            .lastRepeatCount,
        1,
      );
      expect(await store.getPrintJobs(), hasLength(1));

      // Retry through the same coordinator after its prior transaction failed.
      final result = await coordinator.accept(failedEvent);

      expect(result.persisted, isTrue);
      expect(result.giftUnits, 1);
      expect(result.createdJobs, hasLength(1));
      expect(
        coordinator.snapshot.comboProgress.values.single.lastRepeatCount,
        2,
      );
      expect(
        await store.hasProcessedMessage(
          'room-transaction',
          'retry-after-failure',
        ),
        isTrue,
      );
      expect(await store.getPrintJobs(), hasLength(2));
    },
  );

  test('rolls back ID, combo and first job if a later job insert fails',
      () async {
    final coordinator = await GiftEventCoordinator.open(
      store: store,
      commonMsgIdVerified: true,
      jobFactory: DuplicateUnitJobFactory(),
    );

    await expectLater(
      coordinator.accept(
        comboEvent(messageId: 'partial-job-failure', repeatCount: 2),
      ),
      throwsA(isA<Object>()),
    );

    expect(coordinator.snapshot.comboProgress, isEmpty);
    expect(
      await store.hasProcessedMessage(
        'room-transaction',
        'partial-job-failure',
      ),
      isFalse,
    );
    expect((await store.loadSnapshot()).comboProgress, isEmpty);
    expect(await store.getPrintJobs(), isEmpty);
  });

  test('retains processed IDs through reconnect and clears only explicit end',
      () async {
    final coordinator = await GiftEventCoordinator.open(
      store: store,
      commonMsgIdVerified: true,
      jobFactory: PrintJobFactory(random: Random(2)),
    );
    await coordinator.accept(
      comboEvent(messageId: 'keep-me', repeatCount: 1),
    );

    // A network disconnect/reconnect makes no call to clearEndedRoom.
    final replay = await coordinator.accept(
      comboEvent(messageId: 'keep-me', repeatCount: 1),
    );
    expect(replay.duplicate, isTrue);

    await coordinator.clearEndedRoom('room-transaction');
    expect(
      await store.hasProcessedMessage('room-transaction', 'keep-me'),
      isFalse,
    );
    expect((await store.loadSnapshot()).comboProgress, isEmpty);
    // Completed/queued PrintJob history is not erased with session dedupe.
    expect(await store.getPrintJobs(), hasLength(1));
  });

  test('serializes concurrent events in the order they are accepted', () async {
    final coordinator = await GiftEventCoordinator.open(
      store: store,
      commonMsgIdVerified: true,
      jobFactory: PrintJobFactory(random: Random(2)),
    );

    final first = coordinator.accept(
      comboEvent(messageId: 'concurrent-1', repeatCount: 1),
    );
    final second = coordinator.accept(
      comboEvent(messageId: 'concurrent-2', repeatCount: 3),
    );
    final replay = coordinator.accept(
      comboEvent(messageId: 'concurrent-1', repeatCount: 1),
    );

    final results = await Future.wait([first, second, replay]);
    expect(results[0].status, GiftProcessStatus.accepted);
    expect(results[0].giftUnits, 1);
    expect(results[1].status, GiftProcessStatus.accepted);
    expect(results[1].giftUnits, 2);
    expect(results[2].duplicate, isTrue);
    expect(results[2].createdJobs, isEmpty);

    final jobs = await store.getPrintJobs();
    expect(jobs.map((job) => job.unitOrdinal), [1, 2, 3]);
    expect(jobs.map((job) => job.queueSequence), [1, 2, 3]);
    expect(
      coordinator.snapshot.comboProgress.values.single.lastRepeatCount,
      3,
    );
  });

  test('liveEnded clears only the selected room', () async {
    final coordinator = await GiftEventCoordinator.open(
      store: store,
      commonMsgIdVerified: true,
      jobFactory: PrintJobFactory(random: Random(2)),
    );

    final roomA = comboEvent(
      roomId: 'room-a',
      messageId: 'same-message-id',
      repeatCount: 1,
    );
    final roomB = comboEvent(
      roomId: 'room-b',
      messageId: 'same-message-id',
      repeatCount: 1,
    );

    final acceptedA = await coordinator.accept(roomA);
    final acceptedB = await coordinator.accept(roomB);
    expect(acceptedA.persisted, isTrue);
    expect(acceptedB.persisted, isTrue);
    expect(
      await store.hasProcessedMessage('room-a', 'same-message-id'),
      isTrue,
    );
    expect(
      await store.hasProcessedMessage('room-b', 'same-message-id'),
      isTrue,
    );

    await coordinator.clearEndedRoom('room-a');

    expect(
      await store.hasProcessedMessage('room-a', 'same-message-id'),
      isFalse,
    );
    expect(
      await store.hasProcessedMessage('room-b', 'same-message-id'),
      isTrue,
    );
    expect(
      coordinator.snapshot.comboProgress.values
          .map((item) => item.roomId)
          .toList(),
      ['room-b'],
    );

    final replayB = await coordinator.accept(roomB);
    expect(replayB.duplicate, isTrue);
    expect(await store.getPrintJobs(), hasLength(2));
  });

  test('does not persist or create a job while common.msgId is unverified',
      () async {
    // The coordinator default must stay fail-closed until LIVE proof exists.
    final coordinator = await GiftEventCoordinator.open(
      store: store,
      jobFactory: PrintJobFactory(random: Random(2)),
    );
    final result = await coordinator.accept(
      comboEvent(messageId: 'not-yet-safe', repeatCount: 1),
    );

    expect(result.status, GiftProcessStatus.messageIdentityNotVerified);
    expect(result.persisted, isFalse);
    expect(await store.getPrintJobs(), isEmpty);
    expect(
      await store.hasProcessedMessage('room-transaction', 'not-yet-safe'),
      isFalse,
    );
  });

  test('persists the global gift catalogue cache across database reopen',
      () async {
    const payload = '{"version":1,"prices":[{"giftId":17359,"coinPrice":149}]}';
    await store.writeTikTokGiftCatalogCache(
      region: 'id',
      payloadJson: payload,
      fetchedAtMs: 123456,
    );
    final cached = await store.readTikTokGiftCatalogCache('ID');
    expect(cached, isNotNull);
    expect(cached!.payloadJson, payload);
    expect(cached.fetchedAtMs, 123456);

    await store.close();
    store = await SqliteGiftEventStore.open(
      databaseFactory: databaseFactoryFfi,
      path: databasePath,
    );
    final restored = await store.readTikTokGiftCatalogCache('ID');
    expect(restored, isNotNull);
    expect(restored!.payloadJson, payload);
    expect(restored.fetchedAtMs, 123456);
  });

  test('migrates a version-one store while preserving existing message rows',
      () async {
    final legacyPath = directory.path + '/legacy-v1.db';
    final legacyDb = await databaseFactoryFfi.openDatabase(
      legacyPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE processed_messages (
              message_key TEXT PRIMARY KEY,
              room_id TEXT NOT NULL,
              common_msg_id TEXT NOT NULL,
              disposition TEXT NOT NULL,
              processed_at_ms INTEGER NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE combo_progress (
              combo_key TEXT PRIMARY KEY,
              room_id TEXT NOT NULL,
              sender_user_id TEXT NOT NULL,
              gift_id INTEGER NOT NULL,
              group_id INTEGER NOT NULL,
              last_repeat_count INTEGER NOT NULL,
              is_final INTEGER NOT NULL,
              updated_at_ms INTEGER NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE print_jobs (
              sequence INTEGER PRIMARY KEY AUTOINCREMENT,
              job_id TEXT NOT NULL UNIQUE,
              source_message_key TEXT NOT NULL,
              unit_ordinal INTEGER NOT NULL,
              status TEXT NOT NULL,
              individual_coin_price INTEGER,
              payload_json TEXT NOT NULL,
              created_at_ms INTEGER NOT NULL,
              UNIQUE(source_message_key, unit_ordinal)
            )
          ''');
          await db.insert('processed_messages', {
            'message_key': GiftEventProcessor.createMessageKey(
              'old-room',
              'old-message',
            ),
            'room_id': 'old-room',
            'common_msg_id': 'old-message',
            'disposition': 'accepted',
            'processed_at_ms': 1,
          });
        },
      ),
    );
    await legacyDb.close();

    final migrated = await SqliteGiftEventStore.open(
      databaseFactory: databaseFactoryFfi,
      path: legacyPath,
    );
    expect(
      await migrated.hasProcessedMessage('old-room', 'old-message'),
      isTrue,
    );
    expect(await migrated.getFreeEventsEnabled(), isFalse);
    await migrated.writeTikTokGiftCatalogCache(
      region: 'ID',
      payloadJson: '{"version":1,"prices":[]}',
      fetchedAtMs: 2,
    );
    expect(await migrated.readTikTokGiftCatalogCache('ID'), isNotNull);
    await migrated.close();
  });
  test('rejects an entire Gift combo delta when remaining capacity is short',
      () async {
    await store.setPrintQueueSettings(
      const PrintQueueSettings(
        maxWaitingJobs: 2,
        maxFreeWaitingJobs: 1,
        reservedPaidGiftJobs: 1,
      ),
    );
    final coordinator = await GiftEventCoordinator.open(
      store: store,
      commonMsgIdVerified: true,
      jobFactory: PrintJobFactory(random: Random(2)),
    );

    final first = await coordinator.accept(
      comboEvent(messageId: 'capacity-first', repeatCount: 1),
    );
    expect(first.createdJobs, hasLength(1));

    final rejected = await coordinator.accept(
      comboEvent(messageId: 'capacity-delta', repeatCount: 3),
    );
    expect(rejected.status, GiftProcessStatus.queueCapacityExceeded);
    expect(rejected.persisted, isTrue);
    expect(rejected.giftUnits, 2);
    expect(rejected.createdJobs, isEmpty);
    expect(
      coordinator.snapshot.comboProgress.values.single.lastRepeatCount,
      3,
    );
    expect(
      await store.hasProcessedMessage('room-transaction', 'capacity-delta'),
      isTrue,
    );
    expect(await store.getPrintJobs(), hasLength(1));
  });


}
