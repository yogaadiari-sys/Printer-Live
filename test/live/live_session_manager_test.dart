import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:pfp_printer/pfp_printer.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:test/test.dart';

class _FakeLiveConnector implements LiveConnector {
  final _connectionStates =
      StreamController<LiveConnectionState>.broadcast(sync: true);
  final _giftEvents =
      StreamController<NormalizedGiftEvent>.broadcast(sync: true);
  final _activityEvents =
      StreamController<NormalizedLiveActivityEvent>.broadcast(sync: true);
  final _liveEnded = StreamController<String>.broadcast(sync: true);
  final _errors = StreamController<Object>.broadcast(sync: true);

  int connectCalls = 0;
  int disconnectCalls = 0;
  bool disposed = false;

  @override
  Stream<LiveConnectionState> get connectionStates =>
      _connectionStates.stream;

  @override
  Stream<NormalizedGiftEvent> get giftEvents => _giftEvents.stream;

  @override
  Stream<NormalizedLiveActivityEvent> get activityEvents =>
      _activityEvents.stream;

  @override
  Stream<String> get liveEnded => _liveEnded.stream;

  @override
  Stream<Object> get errors => _errors.stream;

  @override
  Future<void> connect({required String username}) async {
    if (disposed) throw StateError('Fake connector is disposed.');
    connectCalls++;
    _connectionStates.add(LiveConnectionState.connecting);
    _connectionStates.add(LiveConnectionState.connected);
  }

  @override
  Future<void> disconnect() async {
    disconnectCalls++;
    _connectionStates.add(LiveConnectionState.disconnected);
  }

  @override
  Future<void> dispose() async {
    if (disposed) return;
    disposed = true;
    await _connectionStates.close();
    await _giftEvents.close();
    await _activityEvents.close();
    await _liveEnded.close();
    await _errors.close();
  }

  void emitGift(NormalizedGiftEvent event) => _giftEvents.add(event);

  void emitConnectionState(LiveConnectionState state) {
    _connectionStates.add(state);
  }

  void emitLiveEnded(String roomId) => _liveEnded.add(roomId);
}

NormalizedGiftEvent _gift({
  required String roomId,
  required String messageId,
  int giftType = 0,
  int groupId = 0,
  int repeatCount = 1,
  int repeatEnd = 1,
}) {
  return NormalizedGiftEvent(
    roomId: roomId,
    commonMsgId: messageId,
    giftId: 77,
    giftName: 'Rose',
    giftType: giftType,
    repeatCount: repeatCount,
    repeatEnd: repeatEnd,
    groupId: groupId,
    senderUserId: 'viewer-1',
    diamondCountPerUnit: 1,
  );
}

Future<void> _seedCommittedRoomState(String databasePath) async {
  final store = await SqliteGiftEventStore.open(
    databaseFactory: databaseFactoryFfi,
    path: databasePath,
  );
  // This verified coordinator creates fixture rows only. The runtime
  // LiveSessionManager in every integration test remains locked to false.
  final coordinator = await GiftEventCoordinator.open(
    store: store,
    commonMsgIdVerified: true,
    jobFactory: PrintJobFactory(random: Random(2)),
  );
  await coordinator.accept(
    _gift(
      roomId: 'room-a',
      messageId: 'message-a',
      giftType: 1,
      groupId: 901,
      repeatCount: 1,
      repeatEnd: 0,
    ),
  );
  await coordinator.accept(
    _gift(
      roomId: 'room-b',
      messageId: 'message-b',
      giftType: 1,
      groupId: 902,
      repeatCount: 1,
      repeatEnd: 0,
    ),
  );
  await store.close();
}

void main() {
  late Directory directory;
  late String databasePath;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('pfp-live-session-');
    databasePath = directory.path + '/live.db';
  });

  tearDown(() async {
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  test(
    'routes a gift burst through one session while unverified IDs fail closed',
    () async {
      final connector = _FakeLiveConnector();
      final manager = await LiveSessionManager.open(
        connector: connector,
        databaseFactory: databaseFactoryFfi,
        databasePath: databasePath,
        jobFactory: PrintJobFactory(),
      );
      final results = <GiftEventCommitResult>[];
      final received = Completer<void>();
      final subscription = manager.giftResults.listen((result) {
        results.add(result);
        if (results.length == 30 && !received.isCompleted) {
          received.complete();
        }
      });

      await manager.connect(username: 'public_test');
      expect(connector.connectCalls, 1);
      await expectLater(
        manager.connect(username: 'another_attempt'),
        throwsA(isA<StateError>()),
      );
      expect(connector.connectCalls, 1);

      for (var index = 0; index < 30; index++) {
        connector.emitGift(
          _gift(roomId: 'room-burst', messageId: 'message-$index'),
        );
      }
      await received.future.timeout(const Duration(seconds: 2));
      await manager.drain();

      expect(results, hasLength(30));
      expect(
        results.every(
          (result) =>
              result.status == GiftProcessStatus.messageIdentityNotVerified &&
              !result.persisted &&
              result.createdJobs.isEmpty,
        ),
        isTrue,
      );

      await subscription.cancel();
      await manager.dispose();

      final reopened = await SqliteGiftEventStore.open(
        databaseFactory: databaseFactoryFfi,
        path: databasePath,
      );
      expect(
        await reopened.hasProcessedMessage('room-burst', 'message-0'),
        isFalse,
      );
      expect((await reopened.loadSnapshot()).comboProgress, isEmpty);
      expect(await reopened.getPrintJobs(), isEmpty);
      await reopened.close();
      expect(connector.connectCalls, 1);
      expect(connector.disposed, isTrue);
    },
  );

  test(
    'network reconnect and disconnect retain persisted session state',
    () async {
      await _seedCommittedRoomState(databasePath);
      final connector = _FakeLiveConnector();
      final manager = await LiveSessionManager.open(
        connector: connector,
        databaseFactory: databaseFactoryFfi,
        databasePath: databasePath,
        jobFactory: PrintJobFactory(),
      );
      final endedRooms = <String>[];
      final endedSubscription = manager.sessionEnded.listen(endedRooms.add);

      await manager.connect(username: 'public_test');
      connector.emitConnectionState(LiveConnectionState.reconnecting);
      connector.emitConnectionState(LiveConnectionState.disconnected);
      await manager.drain();
      expect(endedRooms, isEmpty);

      await manager.disconnect();
      await manager.dispose();
      await endedSubscription.cancel();

      final reopened = await SqliteGiftEventStore.open(
        databaseFactory: databaseFactoryFfi,
        path: databasePath,
      );
      expect(await reopened.hasProcessedMessage('room-a', 'message-a'), isTrue);
      expect(await reopened.hasProcessedMessage('room-b', 'message-b'), isTrue);
      final snapshot = await reopened.loadSnapshot();
      expect(
        snapshot.comboProgress.values.map((item) => item.roomId).toSet(),
        {'room-a', 'room-b'},
      );
      expect(await reopened.getPrintJobs(), hasLength(2));
      await reopened.close();
    },
  );

  test(
    'explicit LIVE end clears only its room and retains PrintJob history',
    () async {
      await _seedCommittedRoomState(databasePath);
      final connector = _FakeLiveConnector();
      final manager = await LiveSessionManager.open(
        connector: connector,
        databaseFactory: databaseFactoryFfi,
        databasePath: databasePath,
        jobFactory: PrintJobFactory(),
      );
      final ended = Completer<String>();
      final subscription = manager.sessionEnded.listen((roomId) {
        if (!ended.isCompleted) ended.complete(roomId);
      });

      await manager.connect(username: 'public_test');
      connector.emitLiveEnded('room-a');
      connector.emitLiveEnded('room-a');
      expect(
        await ended.future.timeout(const Duration(seconds: 2)),
        'room-a',
      );
      await manager.drain();
      await manager.dispose();
      await subscription.cancel();

      final reopened = await SqliteGiftEventStore.open(
        databaseFactory: databaseFactoryFfi,
        path: databasePath,
      );
      expect(
        await reopened.hasProcessedMessage('room-a', 'message-a'),
        isFalse,
      );
      expect(
        await reopened.hasProcessedMessage('room-b', 'message-b'),
        isTrue,
      );
      final snapshot = await reopened.loadSnapshot();
      expect(
        snapshot.comboProgress.values.map((item) => item.roomId).toSet(),
        {'room-b'},
      );
      expect(await reopened.getPrintJobs(), hasLength(2));
      await reopened.close();
    },
  );

  test(
    'loads the global catalogue without enabling event persistence or PrintJobs',
    () async {
      final connector = _FakeLiveConnector();
      final requests = <Uri>[];
      final manager = await LiveSessionManager.open(
        connector: connector,
        databaseFactory: databaseFactoryFfi,
        databasePath: databasePath,
        catalogFetcher: (uri, headers) async {
          requests.add(uri);
          return TikTokGiftCatalogHttpResponse(
            statusCode: 200,
            bodyBytes: utf8.encode(
              jsonEncode({
                'status_code': 0,
                'data': {
                  'gifts': [
                    {'id': 77, 'name': 'Rose', 'diamond_count': 1},
                  ],
                },
              }),
            ),
          );
        },
      );
      expect(requests, hasLength(1));
      expect(requests.single.queryParameters.containsKey('room_id'), isFalse);

      final received = Completer<GiftEventCommitResult>();
      final subscription = manager.giftResults.listen((result) {
        if (!received.isCompleted) received.complete(result);
      });
      await manager.connect(username: 'public_test');
      connector.emitGift(
        _gift(roomId: 'room-catalog', messageId: 'catalog-must-not-print'),
      );

      final result = await received.future.timeout(
        const Duration(seconds: 2),
      );
      expect(result.status, GiftProcessStatus.messageIdentityNotVerified);
      expect(result.persisted, isFalse);
      expect(result.createdJobs, isEmpty);
      await manager.drain();
      await subscription.cancel();
      await manager.dispose();

      final reopened = await SqliteGiftEventStore.open(
        databaseFactory: databaseFactoryFfi,
        path: databasePath,
      );
      expect(await reopened.getPrintJobs(), isEmpty);
      expect(
        await reopened.hasProcessedMessage(
          'room-catalog',
          'catalog-must-not-print',
        ),
        isFalse,
      );
      final cacheEntry = await reopened.readTikTokGiftCatalogCache('ID');
      expect(cacheEntry, isNotNull);
      expect(cacheEntry!.payloadJson, contains('"giftId":77'));
      await reopened.close();
    },
  );

}
