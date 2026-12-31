import 'dart:io';

import 'package:pfp_printer/pfp_printer.dart';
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
}
