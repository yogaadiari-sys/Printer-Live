import 'dart:io';
import 'dart:math';

import 'package:pfp_printer/pfp_printer.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:test/test.dart';

NormalizedGiftEvent comboEvent({
  required String messageId,
  required int repeatCount,
  int repeatEnd = 0,
}) {
  return NormalizedGiftEvent(
    roomId: 'room-transaction',
    commonMsgId: messageId,
    orderId: 'same-order',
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

class FailingPrintJobFactory extends PrintJobFactory {
  @override
  List<PrintJob> createJobs(
    NormalizedGiftEvent event,
    GiftProcessingPlan plan, {
    required int createdAtMs,
  }) {
    throw StateError('Forced failure after message and combo writes.');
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
    expect(
      (await store.getPrintJobs()).map((job) => job.queueSequence),
      [1, 2, 3],
    );
    expect(
      (await store.loadSnapshot()).comboProgress.values.single.lastRepeatCount,
      3,
    );
  });

  test('rolls back message ID and combo when job creation fails', () async {
    final failing = await GiftEventCoordinator.open(
      store: store,
      commonMsgIdVerified: true,
      jobFactory: FailingPrintJobFactory(),
    );
    final event = comboEvent(messageId: 'retry-after-failure', repeatCount: 2);

    await expectLater(
      failing.accept(event),
      throwsA(isA<StateError>()),
    );

    expect(
      await store.hasProcessedMessage(
          'room-transaction', 'retry-after-failure'),
      isFalse,
    );
    expect((await store.loadSnapshot()).comboProgress, isEmpty);
    expect(await store.getPrintJobs(), isEmpty);

    final retry = await GiftEventCoordinator.open(
      store: store,
      commonMsgIdVerified: true,
      jobFactory: PrintJobFactory(random: Random(2)),
    );
    final result = await retry.accept(event);

    expect(result.persisted, isTrue);
    expect(result.giftUnits, 2);
    expect(result.createdJobs, hasLength(2));
    expect(
      await store.hasProcessedMessage(
          'room-transaction', 'retry-after-failure'),
      isTrue,
    );
  });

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

  test('does not persist or create a job while common.msgId is unverified',
      () async {
    final coordinator = await GiftEventCoordinator.open(
      store: store,
      commonMsgIdVerified: false,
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
}
