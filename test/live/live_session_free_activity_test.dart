import 'dart:async';
import 'dart:io';

import 'package:pfp_printer/pfp_printer.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:test/test.dart';

class _FakeConnector implements LiveConnector {
  final _states = StreamController<LiveConnectionState>.broadcast(sync: true);
  final _gifts = StreamController<NormalizedGiftEvent>.broadcast(sync: true);
  final _activities =
      StreamController<NormalizedLiveActivityEvent>.broadcast(sync: true);
  final _ended = StreamController<String>.broadcast(sync: true);
  final _errors = StreamController<Object>.broadcast(sync: true);

  @override
  Stream<LiveConnectionState> get connectionStates => _states.stream;

  @override
  Stream<NormalizedGiftEvent> get giftEvents => _gifts.stream;

  @override
  Stream<NormalizedLiveActivityEvent> get activityEvents => _activities.stream;

  @override
  Stream<String> get liveEnded => _ended.stream;

  @override
  Stream<Object> get errors => _errors.stream;

  @override
  Future<void> connect({required String username}) async {}

  @override
  Future<void> disconnect() async {}

  @override
  Future<void> dispose() async {
    await _states.close();
    await _gifts.close();
    await _activities.close();
    await _ended.close();
    await _errors.close();
  }

  void emitActivity(NormalizedLiveActivityEvent event) {
    _activities.add(event);
  }

  bool get hasActivityListener => _activities.hasListener;

  void endLive(String roomId) {
    _ended.add(roomId);
  }
}

NormalizedLiveActivityEvent _follow(String hash) {
  return NormalizedLiveActivityEvent(
    roomId: 'room-live',
    kind: LiveActivityKind.follow,
    hasActor: true,
    hasContent: false,
    viewerSessionHash: hash,
  );
}

Future<FreeActivityCommitResult> _nextFreeResult(
  LiveSessionManager manager,
) {
  final completer = Completer<FreeActivityCommitResult>();
  late StreamSubscription<FreeActivityCommitResult> subscription;
  subscription = manager.freeActivityResults.listen((result) {
    if (completer.isCompleted) return;
    completer.complete(result);
    unawaited(subscription.cancel());
  });
  return completer.future.timeout(
    const Duration(seconds: 2),
    onTimeout: () {
      unawaited(subscription.cancel());
      throw TimeoutException('Free activity result was not emitted.');
    },
  );
}

void main() {
  late Directory directory;
  late String databasePath;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('pfp-session-free-');
    databasePath = directory.path + '/session-free.db';
  });

  tearDown(() async {
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  test('LiveSessionManager persists Free jobs but does not auto-print',
      () async {
    final connector = _FakeConnector();
    final manager = await LiveSessionManager.open(
      connector: connector,
      databaseFactory: databaseFactoryFfi,
      databasePath: databasePath,
      jobFactory: PrintJobFactory(),
    );
    final ended = Completer<void>();
    final errors = <Object>[];
    final errorSubscription = manager.errors.listen(errors.add);
    final endedSubscription = manager.sessionEnded.listen((_) {
      if (!ended.isCompleted) ended.complete();
    });

    await manager.connect(username: 'public_test');
    expect(connector.hasActivityListener, isTrue);
    expect(await manager.getFreeEventsEnabled(), isFalse);
    final disabledResultFuture = _nextFreeResult(manager);
    connector.emitActivity(_follow('hash-viewer-a'));
    await manager.drain();
    final disabledResult = await disabledResultFuture;
    expect(errors, isEmpty, reason: errors.toString());
    expect(disabledResult.status, FreeActivityCommitStatus.disabled);

    await manager.setFreeEventsEnabled(true);
    final duplicateResultFuture = _nextFreeResult(manager);
    connector.emitActivity(_follow('hash-viewer-a'));
    await manager.drain();
    final duplicateResult = await duplicateResultFuture;
    expect(
      duplicateResult.status,
      FreeActivityCommitStatus.duplicateViewerClaim,
    );

    final newViewerResultFuture = _nextFreeResult(manager);
    connector.emitActivity(_follow('hash-viewer-b'));
    await manager.drain();
    final newViewerResult = await newViewerResultFuture;
    expect(newViewerResult.status, FreeActivityCommitStatus.requestCreated);
    expect(newViewerResult.requests, hasLength(1));

    final likeResultFuture = _nextFreeResult(manager);
    connector.emitActivity(
      NormalizedLiveActivityEvent(
        roomId: 'room-live',
        kind: LiveActivityKind.like,
        hasActor: false,
        hasContent: false,
        likeTotal: 300,
      ),
    );
    await manager.drain();
    final likeResult = await likeResultFuture;
    expect(likeResult.requests, hasLength(3));

    connector.endLive('room-live');
    await manager.drain();
    await ended.future.timeout(const Duration(seconds: 2));

    expect(errors, isEmpty, reason: errors.toString());

    await endedSubscription.cancel();
    await errorSubscription.cancel();
    await manager.dispose();

    final store = await SqliteGiftEventStore.open(
      databaseFactory: databaseFactoryFfi,
      path: databasePath,
    );
    expect(await store.getFreeEventsEnabled(), isTrue);
    final persistedJobs = await store.getPrintJobs();
    expect(persistedJobs, hasLength(4));
    expect(
      persistedJobs.where((job) => job.kind == PrintJobKind.freeActivity),
      hasLength(4),
    );
    final newSessionClaim =
        await store.commitFreeActivity(_follow('hash-viewer-b'));
    expect(newSessionClaim.status, FreeActivityCommitStatus.requestCreated);
    await store.close();
  });
}
