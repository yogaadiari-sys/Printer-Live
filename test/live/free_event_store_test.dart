import 'dart:io';

import 'package:pfp_printer/pfp_printer.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:test/test.dart';

NormalizedLiveActivityEvent _activity({
  required String roomId,
  required LiveActivityKind kind,
  String? viewerHash,
  int? likeTotal,
}) {
  return NormalizedLiveActivityEvent(
    roomId: roomId,
    kind: kind,
    hasActor: viewerHash != null,
    hasContent: kind == LiveActivityKind.comment,
    viewerSessionHash: viewerHash,
    likeTotal: likeTotal,
  );
}

void main() {
  late Directory directory;
  late String databasePath;
  late SqliteGiftEventStore store;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('pfp-free-events-');
    databasePath = directory.path + '/free-events.db';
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

  test('the master Free setting defaults to off and can be changed', () async {
    expect(await store.getFreeEventsEnabled(), isFalse);

    await store.setFreeEventsEnabled(true);
    expect(await store.getFreeEventsEnabled(), isTrue);

    await store.setFreeEventsEnabled(false);
    expect(await store.getFreeEventsEnabled(), isFalse);
  });

  test('Join, Follow, Share, and Comment are claimed per viewer and category',
      () async {
    await store.setFreeEventsEnabled(true);
    const categories = [
      LiveActivityKind.join,
      LiveActivityKind.follow,
      LiveActivityKind.share,
      LiveActivityKind.comment,
    ];

    for (final category in categories) {
      final first = await store.commitFreeActivity(
        _activity(
          roomId: 'room-a',
          kind: category,
          viewerHash: 'viewer-hash-a',
        ),
      );
      expect(first.status, FreeActivityCommitStatus.requestCreated);
      expect(first.requests, hasLength(1));
      expect(first.requests.single.kind, category);
      expect(first.requests.single.profileTemplateId, '01_free_classic');

      final duplicate = await store.commitFreeActivity(
        _activity(
          roomId: 'room-a',
          kind: category,
          viewerHash: 'viewer-hash-a',
        ),
      );
      expect(
        duplicate.status,
        FreeActivityCommitStatus.duplicateViewerClaim,
      );
      expect(duplicate.requests, isEmpty);
    }

    final otherViewer = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.follow,
        viewerHash: 'viewer-hash-b',
      ),
    );
    expect(otherViewer.status, FreeActivityCommitStatus.requestCreated);

    final sameViewerOtherCategory = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.share,
        viewerHash: 'viewer-hash-a',
      ),
    );
    expect(
      sameViewerOtherCategory.status,
      FreeActivityCommitStatus.duplicateViewerClaim,
    );
  });

  test('missing viewer identity cannot claim viewer-based Free events',
      () async {
    await store.setFreeEventsEnabled(true);
    final result = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.follow,
      ),
    );

    expect(result.status, FreeActivityCommitStatus.viewerIdentityMissing);
    expect(result.requests, isEmpty);
  });

  test('Like creates one request at every 100 total Likes', () async {
    await store.setFreeEventsEnabled(true);

    final first = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.like,
        likeTotal: 150,
      ),
    );
    expect(first.requests, hasLength(1));
    expect(first.requests.single.likeMilestone, 100);

    final jump = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.like,
        likeTotal: 350,
      ),
    );
    expect(
      jump.requests.map((request) => request.likeMilestone),
      [200, 300],
    );

    final outOfOrder = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.like,
        likeTotal: 220,
      ),
    );
    expect(outOfOrder.status, FreeActivityCommitStatus.noNewLikeMilestone);
    expect(outOfOrder.requests, isEmpty);

    final repeated = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.like,
        likeTotal: 350,
      ),
    );
    expect(repeated.status, FreeActivityCommitStatus.noNewLikeMilestone);
    expect(repeated.requests, isEmpty);
  });

  test('Like totals continue progressing while Free printing is disabled',
      () async {
    final disabledProgress = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.like,
        likeTotal: 199,
      ),
    );
    expect(disabledProgress.status, FreeActivityCommitStatus.disabled);
    expect(disabledProgress.requests, isEmpty);

    await store.setFreeEventsEnabled(true);
    final nextMilestone = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.like,
        likeTotal: 200,
      ),
    );
    expect(nextMilestone.requests, hasLength(1));
    expect(nextMilestone.requests.single.likeMilestone, 200);
  });

  test('events observed while disabled are claimed but do not print later',
      () async {
    final disabledClaim = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.join,
        viewerHash: 'viewer-hash-a',
      ),
    );
    expect(disabledClaim.status, FreeActivityCommitStatus.disabled);
    expect(disabledClaim.requests, isEmpty);

    await store.setFreeEventsEnabled(true);
    final repeated = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.join,
        viewerHash: 'viewer-hash-a',
      ),
    );
    expect(repeated.status, FreeActivityCommitStatus.duplicateViewerClaim);
  });

  test('LIVE end clears claims and Like progress but keeps the setting',
      () async {
    await store.setFreeEventsEnabled(true);
    await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.follow,
        viewerHash: 'viewer-hash-a',
      ),
    );
    await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.like,
        likeTotal: 300,
      ),
    );

    await store.clearFreeEventState('room-a');

    final followAgain = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.follow,
        viewerHash: 'viewer-hash-a',
      ),
    );
    expect(followAgain.status, FreeActivityCommitStatus.requestCreated);

    final likesReset = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.like,
        likeTotal: 100,
      ),
    );
    expect(likesReset.requests, hasLength(1));
    expect(likesReset.requests.single.likeMilestone, 100);
    expect(await store.getFreeEventsEnabled(), isTrue);
  });
  test('category switches are independent and Free jobs survive restart',
      () async {
    await store.setFreeEventEnabled(LiveActivityKind.follow, true);
    final follow = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.follow,
        viewerHash: 'viewer-hash-a',
      ),
    );
    expect(follow.status, FreeActivityCommitStatus.requestCreated);
    expect(follow.createdJobs, hasLength(1));
    expect(follow.createdJobs.single.kind, PrintJobKind.freeActivity);
    expect(follow.createdJobs.single.freeActivityKind, 'follow');
    expect(follow.createdJobs.single.giftId, isNull);

    final likeDisabled = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.like,
        likeTotal: 100,
      ),
    );
    expect(likeDisabled.status, FreeActivityCommitStatus.disabled);
    expect(likeDisabled.createdJobs, isEmpty);

    final settings = await store.getFreeEventSettings();
    expect(settings.followEnabled, isTrue);
    expect(settings.likeEnabled, isFalse);
    expect(await store.getPrintJobs(), hasLength(1));

    await store.close();
    store = await SqliteGiftEventStore.open(
      databaseFactory: databaseFactoryFfi,
      path: databasePath,
    );
    final restored = await store.getPrintJobs();
    expect(restored, hasLength(1));
    expect(restored.single.kind, PrintJobKind.freeActivity);
    expect(restored.single.freeActivityKind, 'follow');
    expect((await store.getFreeEventSettings()).followEnabled, isTrue);
  });

  test('Free queue cap rejects job but consumes the viewer claim', () async {
    await store.setFreeEventEnabled(LiveActivityKind.follow, true);
    await store.setPrintQueueSettings(
      const PrintQueueSettings(
        maxWaitingJobs: 2,
        maxFreeWaitingJobs: 1,
        reservedPaidGiftJobs: 1,
      ),
    );

    final accepted = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.follow,
        viewerHash: 'viewer-hash-a',
      ),
    );
    expect(accepted.createdJobs, hasLength(1));

    final rejected = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.follow,
        viewerHash: 'viewer-hash-b',
      ),
    );
    expect(rejected.status, FreeActivityCommitStatus.queueCapacityExceeded);
    expect(rejected.requests, isEmpty);
    expect(rejected.createdJobs, isEmpty);

    final replay = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.follow,
        viewerHash: 'viewer-hash-b',
      ),
    );
    expect(replay.status, FreeActivityCommitStatus.duplicateViewerClaim);

    await store.setFreeEventEnabled(LiveActivityKind.like, true);
    final likeCapacityRejected = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.like,
        likeTotal: 300,
      ),
    );
    expect(
      likeCapacityRejected.status,
      FreeActivityCommitStatus.queueCapacityExceeded,
    );
    expect(likeCapacityRejected.createdJobs, isEmpty);

    final likeReplay = await store.commitFreeActivity(
      _activity(
        roomId: 'room-a',
        kind: LiveActivityKind.like,
        likeTotal: 300,
      ),
    );
    expect(likeReplay.status, FreeActivityCommitStatus.noNewLikeMilestone);
    expect(await store.getPrintJobs(), hasLength(1));
  });

  test('queue defaults are persisted and invalid limits are rejected',
      () async {
    final defaults = await store.getPrintQueueSettings();
    expect(defaults.maxWaitingJobs, 1000);
    expect(defaults.maxFreeWaitingJobs, 800);
    expect(defaults.reservedPaidGiftJobs, 200);
    await expectLater(
      store.setPrintQueueSettings(
        const PrintQueueSettings(
          maxWaitingJobs: 100,
          maxFreeWaitingJobs: 90,
          reservedPaidGiftJobs: 20,
        ),
      ),
      throwsArgumentError,
    );
    await store.setPrintQueueSettings(
      const PrintQueueSettings(
        maxWaitingJobs: 150,
        maxFreeWaitingJobs: 100,
        reservedPaidGiftJobs: 50,
      ),
    );
    await store.close();
    store = await SqliteGiftEventStore.open(
      databaseFactory: databaseFactoryFfi,
      path: databasePath,
    );
    final restoredSettings = await store.getPrintQueueSettings();
    expect(restoredSettings.maxWaitingJobs, 150);
    expect(restoredSettings.maxFreeWaitingJobs, 100);
    expect(restoredSettings.reservedPaidGiftJobs, 50);
  });

  test('migrates v3 Free master settings and creates queue defaults', () async {
    final legacyPath = directory.path + '/legacy-v3.db';
    final legacyDatabase = await databaseFactoryFfi.openDatabase(
      legacyPath,
      options: OpenDatabaseOptions(
        version: 3,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE free_event_settings (
              setting_id INTEGER PRIMARY KEY CHECK(setting_id = 1),
              enabled INTEGER NOT NULL CHECK(enabled IN (0, 1))
            )
          ''');
          await db.insert('free_event_settings', {
            'setting_id': 1,
            'enabled': 1,
          });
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
        },
      ),
    );
    await legacyDatabase.close();

    final migratedStore = await SqliteGiftEventStore.open(
      databaseFactory: databaseFactoryFfi,
      path: legacyPath,
    );
    try {
      final freeSettings = await migratedStore.getFreeEventSettings();
      expect(freeSettings.joinEnabled, isTrue);
      expect(freeSettings.followEnabled, isTrue);
      expect(freeSettings.shareEnabled, isTrue);
      expect(freeSettings.commentEnabled, isTrue);
      expect(freeSettings.likeEnabled, isTrue);

      final queueSettings = await migratedStore.getPrintQueueSettings();
      expect(queueSettings.maxWaitingJobs, 1000);
      expect(queueSettings.maxFreeWaitingJobs, 800);
      expect(queueSettings.reservedPaidGiftJobs, 200);
    } finally {
      await migratedStore.close();
    }
  });

}
