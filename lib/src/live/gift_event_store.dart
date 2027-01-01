import 'dart:async';
import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';

import 'free_event_processor.dart';
import 'gift_event_processor.dart';
import 'normalized_gift_event.dart';
import 'normalized_live_activity_event.dart';
import 'print_job.dart';
import 'tiktok_gift_coin_price_catalog.dart';

class PrintQueueSettings {
  const PrintQueueSettings({
    this.maxWaitingJobs = 1000,
    this.maxFreeWaitingJobs = 800,
    this.reservedPaidGiftJobs = 200,
  });

  final int maxWaitingJobs;
  final int maxFreeWaitingJobs;
  final int reservedPaidGiftJobs;

  void validate() {
    if (maxWaitingJobs < 1 ||
        maxFreeWaitingJobs < 0 ||
        reservedPaidGiftJobs < 0 ||
        maxFreeWaitingJobs + reservedPaidGiftJobs > maxWaitingJobs) {
      throw ArgumentError(
        'Queue limits must be non-negative and Free plus Gift reserve '
        'must not exceed the total waiting-job limit.',
      );
    }
  }

  factory PrintQueueSettings.fromDatabaseRow(Map<String, Object?> row) {
    return PrintQueueSettings(
      maxWaitingJobs: row['max_waiting_jobs']! as int,
      maxFreeWaitingJobs: row['max_free_waiting_jobs']! as int,
      reservedPaidGiftJobs: row['reserved_paid_gift_jobs']! as int,
    );
  }
}

class GiftEventCommitResult {
  const GiftEventCommitResult({
    required this.status,
    required this.persisted,
    required this.snapshot,
    this.giftUnits = 0,
    this.sourceDiamondUnits,
    this.createdJobs = const [],
  });

  final GiftProcessStatus status;

  /// True only when the transaction committed a new message record.
  final bool persisted;
  final GiftProcessorSnapshot snapshot;
  final int giftUnits;
  final int? sourceDiamondUnits;
  final List<PrintJob> createdJobs;

  bool get duplicate => status == GiftProcessStatus.duplicateMessage;
}

/// Durable SQLite store for message deduplication, combo progress, and jobs.
///
/// The event record, combo update, and all unit-level PrintJobs are written
/// inside a single SQLite transaction. A failed insert rolls all three back.
class SqliteGiftEventStore implements TikTokGiftCatalogCacheStore {
  SqliteGiftEventStore._(this._database);

  final Database _database;
  bool _closed = false;

  static Future<SqliteGiftEventStore> open({
    required DatabaseFactory databaseFactory,
    required String path,
  }) async {
    final database = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 4,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
          await db.execute('PRAGMA busy_timeout = 5000');
        },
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
          await db.execute(
            'CREATE INDEX processed_messages_room_idx '
            'ON processed_messages(room_id)',
          );
          await db.execute('''
            CREATE TABLE combo_progress (
              combo_key TEXT PRIMARY KEY,
              room_id TEXT NOT NULL,
              sender_user_id TEXT NOT NULL,
              gift_id INTEGER NOT NULL,
              group_id INTEGER NOT NULL,
              last_repeat_count INTEGER NOT NULL CHECK(last_repeat_count >= 0),
              is_final INTEGER NOT NULL CHECK(is_final IN (0, 1)),
              updated_at_ms INTEGER NOT NULL
            )
          ''');
          await db.execute(
            'CREATE INDEX combo_progress_room_idx '
            'ON combo_progress(room_id)',
          );
          await db.execute('''
            CREATE TABLE print_jobs (
              sequence INTEGER PRIMARY KEY AUTOINCREMENT,
              job_id TEXT NOT NULL UNIQUE,
              source_message_key TEXT NOT NULL,
              unit_ordinal INTEGER NOT NULL CHECK(unit_ordinal > 0),
              status TEXT NOT NULL,
              job_kind TEXT NOT NULL DEFAULT 'gift',
              individual_coin_price INTEGER,
              payload_json TEXT NOT NULL,
              created_at_ms INTEGER NOT NULL,
              UNIQUE(source_message_key, unit_ordinal)
            )
          ''');
          await db.execute(
            'CREATE INDEX print_jobs_dispatch_idx '
            'ON print_jobs(status, individual_coin_price DESC, sequence ASC)',
          );
          await db.execute('''
            CREATE TABLE gift_catalog_cache (
              region TEXT PRIMARY KEY,
              payload_json TEXT NOT NULL,
              fetched_at_ms INTEGER NOT NULL
            )
          ''');

          await db.execute('''
            CREATE TABLE free_event_settings (
              setting_id INTEGER PRIMARY KEY CHECK(setting_id = 1),
              enabled INTEGER NOT NULL CHECK(enabled IN (0, 1)),
              join_enabled INTEGER NOT NULL DEFAULT 0 CHECK(join_enabled IN (0, 1)),
              follow_enabled INTEGER NOT NULL DEFAULT 0 CHECK(follow_enabled IN (0, 1)),
              share_enabled INTEGER NOT NULL DEFAULT 0 CHECK(share_enabled IN (0, 1)),
              comment_enabled INTEGER NOT NULL DEFAULT 0 CHECK(comment_enabled IN (0, 1)),
              like_enabled INTEGER NOT NULL DEFAULT 0 CHECK(like_enabled IN (0, 1))
            )
          ''');
          await db.insert('free_event_settings', {
            'setting_id': 1,
            'enabled': 0,
          });
          await db.execute('''
            CREATE TABLE free_event_claims (
              room_id TEXT NOT NULL,
              event_kind TEXT NOT NULL,
              viewer_session_hash TEXT NOT NULL,
              created_at_ms INTEGER NOT NULL,
              PRIMARY KEY(room_id, event_kind, viewer_session_hash)
            )
          ''');
          await db.execute(
            'CREATE INDEX free_event_claims_room_idx '
            'ON free_event_claims(room_id)',
          );
          await db.execute('''
            CREATE TABLE like_session_progress (
              room_id TEXT PRIMARY KEY,
              max_like_total INTEGER NOT NULL CHECK(max_like_total >= 0),
              updated_at_ms INTEGER NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE print_queue_settings (
              setting_id INTEGER PRIMARY KEY CHECK(setting_id = 1),
              max_waiting_jobs INTEGER NOT NULL CHECK(max_waiting_jobs > 0),
              max_free_waiting_jobs INTEGER NOT NULL CHECK(max_free_waiting_jobs >= 0),
              reserved_paid_gift_jobs INTEGER NOT NULL CHECK(reserved_paid_gift_jobs >= 0)
            )
          ''');
          await db.insert('print_queue_settings', {
            'setting_id': 1,
            'max_waiting_jobs': 1000,
            'max_free_waiting_jobs': 800,
            'reserved_paid_gift_jobs': 200,
          });
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('''
              CREATE TABLE gift_catalog_cache (
                region TEXT PRIMARY KEY,
                payload_json TEXT NOT NULL,
                fetched_at_ms INTEGER NOT NULL
              )
            ''');
          }
          if (oldVersion < 3) {
            await db.execute('''
              CREATE TABLE free_event_settings (
                setting_id INTEGER PRIMARY KEY CHECK(setting_id = 1),
                enabled INTEGER NOT NULL CHECK(enabled IN (0, 1))
              )
            ''');
            await db.insert('free_event_settings', {
              'setting_id': 1,
              'enabled': 0,
            });
            await db.execute('''
              CREATE TABLE free_event_claims (
                room_id TEXT NOT NULL,
                event_kind TEXT NOT NULL,
                viewer_session_hash TEXT NOT NULL,
                created_at_ms INTEGER NOT NULL,
                PRIMARY KEY(room_id, event_kind, viewer_session_hash)
              )
            ''');
            await db.execute(
              'CREATE INDEX free_event_claims_room_idx '
              'ON free_event_claims(room_id)',
            );
            await db.execute('''
              CREATE TABLE like_session_progress (
                room_id TEXT PRIMARY KEY,
                max_like_total INTEGER NOT NULL CHECK(max_like_total >= 0),
                updated_at_ms INTEGER NOT NULL
              )
            ''');
          }
          if (oldVersion < 4) {
            for (final column in [
              'join_enabled',
              'follow_enabled',
              'share_enabled',
              'comment_enabled',
              'like_enabled',
            ]) {
              await db.execute(
                'ALTER TABLE free_event_settings ADD COLUMN ' +
                    column +
                    ' INTEGER NOT NULL DEFAULT 0 CHECK(' +
                    column +
                    ' IN (0, 1))',
              );
            }
            // Preserve the old master setting when migrating existing data.
            await db.execute('''
              UPDATE free_event_settings
              SET join_enabled = enabled,
                  follow_enabled = enabled,
                  share_enabled = enabled,
                  comment_enabled = enabled,
                  like_enabled = enabled
              WHERE setting_id = 1
            ''');
            await db.execute(
              "ALTER TABLE print_jobs ADD COLUMN job_kind TEXT NOT NULL DEFAULT 'gift'",
            );
            await db.execute('''
              CREATE TABLE print_queue_settings (
                setting_id INTEGER PRIMARY KEY CHECK(setting_id = 1),
                max_waiting_jobs INTEGER NOT NULL CHECK(max_waiting_jobs > 0),
                max_free_waiting_jobs INTEGER NOT NULL CHECK(max_free_waiting_jobs >= 0),
                reserved_paid_gift_jobs INTEGER NOT NULL CHECK(reserved_paid_gift_jobs >= 0)
              )
            ''');
            await db.insert('print_queue_settings', {
              'setting_id': 1,
              'max_waiting_jobs': 1000,
              'max_free_waiting_jobs': 800,
              'reserved_paid_gift_jobs': 200,
            });
          }
        },
      ),
    );
    return SqliteGiftEventStore._(database);
  }

  /// Called by the single session coordinator with its last committed
  /// snapshot. The transaction checks the message key and atomically writes
  /// the message, combo update, and any generated PrintJobs. Combo rows are
  /// not reloaded from SQLite for each event.
  ///
  /// A single [GiftEventCoordinator] must own this store while a LIVE session
  /// is active. The coordinator serializes event acceptance, so this snapshot
  /// stays in step with successful SQLite commits. Loading every combo row
  /// inside every event transaction would repeat work proportional to the
  /// number of active combos.
  Future<GiftEventCommitResult> commitEvent({
    required NormalizedGiftEvent event,
    required GiftEventProcessor processor,
    required PrintJobFactory jobFactory,
    required GiftProcessorSnapshot currentSnapshot,
    int? nowMs,
  }) async {
    _ensureOpen();
    final timestamp = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final plan = processor.prepare(
      event,
      snapshot: currentSnapshot,
    );

    final messageKey = plan.messageKey;
    if (!plan.shouldPersistMessage || messageKey == null) {
      // In particular, commonMsgIdVerified=false stops here: no SQLite
      // transaction, processed-message row, combo write, or PrintJob.
      return GiftEventCommitResult(
        status: plan.status,
        persisted: false,
        snapshot: currentSnapshot,
        giftUnits: plan.giftUnits,
        sourceDiamondUnits: plan.sourceDiamondUnits,
      );
    }

    return _database.transaction((txn) async {
      final previousMessage = await txn.query(
        'processed_messages',
        columns: ['message_key'],
        where: 'message_key = ?',
        whereArgs: [messageKey],
        limit: 1,
      );
      if (previousMessage.isNotEmpty) {
        return GiftEventCommitResult(
          status: GiftProcessStatus.duplicateMessage,
          persisted: false,
          snapshot: currentSnapshot,
        );
      }

      final jobs = jobFactory.createJobs(
        event,
        plan,
        createdAtMs: timestamp,
      );
      final queueAvailable = jobs.isEmpty ||
          await _hasQueueCapacity(
            txn,
            jobs.length,
            kind: PrintJobKind.gift,
          );
      final commitStatus = queueAvailable
          ? plan.status
          : GiftProcessStatus.queueCapacityExceeded;

      // Consume the complete event delta even when capacity rejects it.
      // Never partially insert a multi-unit Gift combo.
      await txn.insert('processed_messages', {
        'message_key': messageKey,
        'room_id': event.roomId.trim(),
        'common_msg_id': event.commonMsgId!.trim(),
        'disposition': commitStatus.name,
        'processed_at_ms': timestamp,
      });

      final progress = plan.comboProgressUpdate;
      if (progress != null) {
        await txn.insert(
          'combo_progress',
          {
            'combo_key': progress.key,
            'room_id': progress.roomId,
            'sender_user_id': progress.senderUserId,
            'gift_id': progress.giftId,
            'group_id': progress.groupId,
            'last_repeat_count': progress.lastRepeatCount,
            'is_final': progress.isFinal ? 1 : 0,
            'updated_at_ms': timestamp,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final persistedJobs = <PrintJob>[];
      if (queueAvailable) {
        for (final job in jobs) {
          final sequence = await txn.insert('print_jobs', {
            'job_id': job.id,
            'source_message_key': job.sourceMessageKey,
            'unit_ordinal': job.unitOrdinal,
            'status': job.status.name,
            'job_kind': PrintJobKind.gift.name,
            'individual_coin_price': job.individualCoinPrice,
            'payload_json': jsonEncode(job.toJson()),
            'created_at_ms': job.createdAtMs,
          });
          final persistedJob = job.withQueueSequence(sequence);
          await txn.update(
            'print_jobs',
            {'payload_json': jsonEncode(persistedJob.toJson())},
            where: 'job_id = ?',
            whereArgs: [job.id],
          );
          persistedJobs.add(persistedJob);
        }
      }

      return GiftEventCommitResult(
        status: commitStatus,
        persisted: true,
        snapshot: plan.nextSnapshot,
        giftUnits: plan.giftUnits,
        sourceDiamondUnits: plan.sourceDiamondUnits,
        createdJobs: List.unmodifiable(persistedJobs),
      );
    });
  }

  @override
  Future<TikTokGiftCatalogCacheEntry?> readTikTokGiftCatalogCache(
    String region,
  ) async {
    _ensureOpen();
    final cleanRegion = region.trim().toUpperCase();
    final rows = await _database.query(
      'gift_catalog_cache',
      columns: ['payload_json', 'fetched_at_ms'],
      where: 'region = ?',
      whereArgs: [cleanRegion],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return TikTokGiftCatalogCacheEntry(
      payloadJson: rows.single['payload_json']! as String,
      fetchedAtMs: rows.single['fetched_at_ms']! as int,
    );
  }

  @override
  Future<void> writeTikTokGiftCatalogCache({
    required String region,
    required String payloadJson,
    required int fetchedAtMs,
  }) async {
    _ensureOpen();
    final cleanRegion = region.trim().toUpperCase();
    await _database.insert(
      'gift_catalog_cache',
      {
        'region': cleanRegion,
        'payload_json': payloadJson,
        'fetched_at_ms': fetchedAtMs,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<FreeActivitySettings> getFreeEventSettings() async {
    _ensureOpen();
    return _readFreeActivitySettings(_database);
  }

  Future<void> setFreeEventEnabled(
    LiveActivityKind kind,
    bool enabled,
  ) async {
    _ensureOpen();
    await _database.transaction((txn) async {
      final current = await _readFreeActivitySettings(txn);
      final next = current.withCategory(kind, enabled);
      await txn.update(
        'free_event_settings',
        {
          ...next.toDatabaseValues(),
          'enabled': next.allEnabled ? 1 : 0,
        },
        where: 'setting_id = 1',
      );
    });
  }

  /// Compatibility convenience for callers intentionally toggling all
  /// categories together. Event processing reads individual category flags.
  Future<bool> getFreeEventsEnabled() async {
    final settings = await getFreeEventSettings();
    return settings.allEnabled;
  }

  Future<void> setFreeEventsEnabled(bool enabled) async {
    _ensureOpen();
    final value = enabled ? 1 : 0;
    await _database.update(
      'free_event_settings',
      {
        'enabled': value,
        'join_enabled': value,
        'follow_enabled': value,
        'share_enabled': value,
        'comment_enabled': value,
        'like_enabled': value,
      },
      where: 'setting_id = 1',
    );
  }

  Future<PrintQueueSettings> getPrintQueueSettings() async {
    _ensureOpen();
    return _readPrintQueueSettings(_database);
  }

  Future<void> setPrintQueueSettings(PrintQueueSettings settings) async {
    _ensureOpen();
    settings.validate();
    await _database.insert(
      'print_queue_settings',
      {
        'setting_id': 1,
        'max_waiting_jobs': settings.maxWaitingJobs,
        'max_free_waiting_jobs': settings.maxFreeWaitingJobs,
        'reserved_paid_gift_jobs': settings.reservedPaidGiftJobs,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Commits one activity claim or the new Like total in SQLite.
  ///
  /// Viewer-based claims store only a room-scoped hash, never the raw user ID.
  /// Like progress stores the maximum aggregate total so duplicate or
  /// out-of-order Like updates cannot create the same milestone twice.
  /// An event observed while its own category is disabled is consumed without
  /// creating a job, preventing retroactive printing when that category is
  /// re-enabled.
  Future<FreeActivityCommitResult> commitFreeActivity(
    NormalizedLiveActivityEvent event, {
    int? nowMs,
  }) async {
    _ensureOpen();
    final roomId = event.roomId.trim();
    if (roomId.isEmpty) {
      throw ArgumentError.value(
          event.roomId, 'event.roomId', 'must not be empty');
    }
    final timestamp = nowMs ?? DateTime.now().millisecondsSinceEpoch;

    return _database.transaction((txn) async {
      final settings = await _readFreeActivitySettings(txn);
      final enabled = settings.isEnabled(event.kind);

      if (event.kind == LiveActivityKind.like) {
        final total = event.likeTotal;
        if (total == null || total < 0) {
          return FreeActivityCommitResult(
            status: FreeActivityCommitStatus.likeTotalMissing,
            printingEnabled: enabled,
          );
        }

        final progressRows = await txn.query(
          'like_session_progress',
          columns: ['max_like_total'],
          where: 'room_id = ?',
          whereArgs: [roomId],
          limit: 1,
        );
        final previousTotal = progressRows.isEmpty
            ? 0
            : progressRows.single['max_like_total']! as int;
        if (total <= previousTotal) {
          return FreeActivityCommitResult(
            status: FreeActivityCommitStatus.noNewLikeMilestone,
            printingEnabled: enabled,
            previousLikeTotal: previousTotal,
            currentLikeTotal: total,
          );
        }

        await txn.insert(
          'like_session_progress',
          {
            'room_id': roomId,
            'max_like_total': total,
            'updated_at_ms': timestamp,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        final firstMilestone = (previousTotal ~/ 100 + 1) * 100;
        final lastMilestone = (total ~/ 100) * 100;
        if (firstMilestone > lastMilestone) {
          return FreeActivityCommitResult(
            status: FreeActivityCommitStatus.noNewLikeMilestone,
            printingEnabled: enabled,
            previousLikeTotal: previousTotal,
            currentLikeTotal: total,
          );
        }
        if (!enabled) {
          return FreeActivityCommitResult(
            status: FreeActivityCommitStatus.disabled,
            printingEnabled: false,
            previousLikeTotal: previousTotal,
            currentLikeTotal: total,
          );
        }

        final requests = <FreePrintRequest>[
          for (var milestone = firstMilestone;
              milestone <= lastMilestone;
              milestone += 100)
            FreePrintRequest.forLikeMilestone(
              roomId: roomId,
              milestone: milestone,
              createdAtMs: timestamp,
            ),
        ];
        final persistedJobs = await _persistFreeRequests(txn, requests);
        if (persistedJobs == null) {
          return FreeActivityCommitResult(
            status: FreeActivityCommitStatus.queueCapacityExceeded,
            printingEnabled: true,
            previousLikeTotal: previousTotal,
            currentLikeTotal: total,
          );
        }
        return FreeActivityCommitResult(
          status: FreeActivityCommitStatus.requestCreated,
          printingEnabled: true,
          requests: List.unmodifiable(requests),
          createdJobs: List.unmodifiable(persistedJobs),
          previousLikeTotal: previousTotal,
          currentLikeTotal: total,
        );
      }

      final viewerHash = event.viewerSessionHash?.trim();
      if (viewerHash == null || viewerHash.isEmpty) {
        return FreeActivityCommitResult(
          status: FreeActivityCommitStatus.viewerIdentityMissing,
          printingEnabled: enabled,
        );
      }

      final existingClaims = await txn.query(
        'free_event_claims',
        columns: ['viewer_session_hash'],
        where: 'room_id = ? AND event_kind = ? AND viewer_session_hash = ?',
        whereArgs: [roomId, event.kind.name, viewerHash],
        limit: 1,
      );
      if (existingClaims.isNotEmpty) {
        return FreeActivityCommitResult(
          status: FreeActivityCommitStatus.duplicateViewerClaim,
          printingEnabled: enabled,
        );
      }

      await txn.insert('free_event_claims', {
        'room_id': roomId,
        'event_kind': event.kind.name,
        'viewer_session_hash': viewerHash,
        'created_at_ms': timestamp,
      });
      if (!enabled) {
        return FreeActivityCommitResult(
          status: FreeActivityCommitStatus.disabled,
          printingEnabled: false,
        );
      }

      final requests = [
        FreePrintRequest.forViewer(
          roomId: roomId,
          kind: event.kind,
          viewerSessionHash: viewerHash,
          createdAtMs: timestamp,
        ),
      ];
      final persistedJobs = await _persistFreeRequests(txn, requests);
      if (persistedJobs == null) {
        return FreeActivityCommitResult(
          status: FreeActivityCommitStatus.queueCapacityExceeded,
          printingEnabled: true,
        );
      }
      return FreeActivityCommitResult(
        status: FreeActivityCommitStatus.requestCreated,
        printingEnabled: true,
        requests: List.unmodifiable(requests),
        createdJobs: List.unmodifiable(persistedJobs),
      );
    });
  }

  Future<FreeActivitySettings> _readFreeActivitySettings(
    DatabaseExecutor executor,
  ) async {
    final rows = await executor.query(
      'free_event_settings',
      columns: [
        'join_enabled',
        'follow_enabled',
        'share_enabled',
        'comment_enabled',
        'like_enabled',
      ],
      where: 'setting_id = 1',
      limit: 1,
    );
    if (rows.isEmpty) return const FreeActivitySettings();
    return FreeActivitySettings.fromDatabaseRow(rows.single);
  }

  Future<PrintQueueSettings> _readPrintQueueSettings(
    DatabaseExecutor executor,
  ) async {
    final rows = await executor.query(
      'print_queue_settings',
      columns: [
        'max_waiting_jobs',
        'max_free_waiting_jobs',
        'reserved_paid_gift_jobs',
      ],
      where: 'setting_id = 1',
      limit: 1,
    );
    if (rows.isEmpty) return const PrintQueueSettings();
    return PrintQueueSettings.fromDatabaseRow(rows.single);
  }

  Future<bool> _hasQueueCapacity(
    DatabaseExecutor executor,
    int incomingJobs, {
    required PrintJobKind kind,
  }) async {
    if (incomingJobs <= 0) return true;
    final settings = await _readPrintQueueSettings(executor);
    final usageRows = await executor.rawQuery('''
      SELECT
        COUNT(*) AS total_waiting,
        SUM(CASE WHEN job_kind = ? THEN 1 ELSE 0 END) AS free_waiting
      FROM print_jobs
      WHERE status IN (?, ?, ?)
    ''', [
      PrintJobKind.freeActivity.name,
      PrintJobStatus.awaitingCoinPrice.name,
      PrintJobStatus.ready.name,
      PrintJobStatus.waiting.name,
    ]);
    final totalWaiting = (usageRows.single['total_waiting'] as num).toInt();
    final freeWaiting =
        ((usageRows.single['free_waiting'] as num?) ?? 0).toInt();

    if (totalWaiting + incomingJobs > settings.maxWaitingJobs) return false;
    if (kind == PrintJobKind.freeActivity &&
        freeWaiting + incomingJobs > settings.maxFreeWaitingJobs) {
      return false;
    }
    return true;
  }

  Future<List<PrintJob>?> _persistFreeRequests(
    DatabaseExecutor executor,
    List<FreePrintRequest> requests,
  ) async {
    if (requests.isEmpty) return const [];
    if (!await _hasQueueCapacity(
      executor,
      requests.length,
      kind: PrintJobKind.freeActivity,
    )) {
      return null;
    }

    final persistedJobs = <PrintJob>[];
    for (final request in requests) {
      final job = PrintJob(
        kind: PrintJobKind.freeActivity,
        id: request.id,
        sourceMessageKey: request.id,
        roomId: request.roomId,
        freeActivityKind: request.kind.name,
        viewerSessionHash: request.viewerSessionHash,
        likeMilestone: request.likeMilestone,
        unitOrdinal: 1,
        profile: PrintCardProfile(
          primaryTemplateId: request.profileTemplateId,
        ),
        status: PrintJobStatus.ready,
        createdAtMs: request.createdAtMs,
      );
      final sequence = await executor.insert('print_jobs', {
        'job_id': job.id,
        'source_message_key': job.sourceMessageKey,
        'unit_ordinal': job.unitOrdinal,
        'status': job.status.name,
        'job_kind': PrintJobKind.freeActivity.name,
        'individual_coin_price': null,
        'payload_json': jsonEncode(job.toJson()),
        'created_at_ms': job.createdAtMs,
      });
      final persistedJob = job.withQueueSequence(sequence);
      await executor.update(
        'print_jobs',
        {'payload_json': jsonEncode(persistedJob.toJson())},
        where: 'job_id = ?',
        whereArgs: [job.id],
      );
      persistedJobs.add(persistedJob);
    }
    return persistedJobs;
  }

  Future<void> clearFreeEventState(String roomId) async {
    _ensureOpen();
    final cleanRoomId = roomId.trim();
    if (cleanRoomId.isEmpty) {
      throw ArgumentError.value(roomId, 'roomId', 'must not be empty');
    }
    await _database.transaction((txn) async {
      await txn.delete(
        'free_event_claims',
        where: 'room_id = ?',
        whereArgs: [cleanRoomId],
      );
      await txn.delete(
        'like_session_progress',
        where: 'room_id = ?',
        whereArgs: [cleanRoomId],
      );
    });
  }

  Future<GiftProcessorSnapshot> loadSnapshot() async {
    _ensureOpen();
    return _loadSnapshot(_database);
  }

  Future<List<PrintJob>> getPrintJobs() async {
    _ensureOpen();
    final rows = await _database.query(
      'print_jobs',
      columns: ['payload_json'],
      orderBy: 'sequence ASC',
    );
    return List.unmodifiable([
      for (final row in rows)
        PrintJob.fromJson(
          jsonDecode(row['payload_json']! as String) as Map<String, dynamic>,
        ),
    ]);
  }

  Future<bool> hasProcessedMessage(String roomId, String commonMsgId) async {
    _ensureOpen();
    final key = GiftEventProcessor.createMessageKey(roomId, commonMsgId);
    final rows = await _database.query(
      'processed_messages',
      columns: ['message_key'],
      where: 'message_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Must only be called after an explicit LIVE-ended signal, never on a
  /// network disconnect/reconnect. PrintJob history is intentionally retained.
  Future<GiftProcessorSnapshot> clearEndedRoom(
    String roomId, {
    required GiftProcessorSnapshot currentSnapshot,
  }) async {
    _ensureOpen();
    final cleanRoomId = roomId.trim();
    if (cleanRoomId.isEmpty) {
      throw ArgumentError.value(roomId, 'roomId', 'must not be empty');
    }
    await _database.transaction((txn) async {
      await txn.delete(
        'processed_messages',
        where: 'room_id = ?',
        whereArgs: [cleanRoomId],
      );
      await txn.delete(
        'combo_progress',
        where: 'room_id = ?',
        whereArgs: [cleanRoomId],
      );
    });
    // The in-memory state is the same committed snapshot used by the one
    // session coordinator; remove this room without re-reading the full table.
    return currentSnapshot.withoutRoom(cleanRoomId);
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _database.close();
  }

  void _ensureOpen() {
    if (_closed) throw StateError('Gift event store has been closed.');
  }

  static Future<GiftProcessorSnapshot> _loadSnapshot(
    DatabaseExecutor executor,
  ) async {
    final rows = await executor.query('combo_progress');
    final progress = <String, GiftComboProgress>{};
    for (final row in rows) {
      final item = GiftComboProgress(
        roomId: row['room_id']! as String,
        senderUserId: row['sender_user_id']! as String,
        giftId: row['gift_id']! as int,
        groupId: row['group_id']! as int,
        lastRepeatCount: row['last_repeat_count']! as int,
        isFinal: row['is_final']! as int == 1,
      );
      progress[item.key] = item;
    }
    return GiftProcessorSnapshot(comboProgress: progress);
  }
}

/// Serializes incoming events through one coordinator and publishes in-memory
/// state only after the SQLite transaction has committed.
class GiftEventCoordinator {
  GiftEventCoordinator._({
    required this.store,
    required this.processor,
    required this.jobFactory,
    required GiftProcessorSnapshot snapshot,
  }) : _snapshot = snapshot;

  final SqliteGiftEventStore store;
  final GiftEventProcessor processor;
  final PrintJobFactory jobFactory;
  GiftProcessorSnapshot _snapshot;
  Future<void> _tail = Future<void>.value();

  static Future<GiftEventCoordinator> open({
    required SqliteGiftEventStore store,
    bool commonMsgIdVerified = false,
    required PrintJobFactory jobFactory,
  }) async {
    final snapshot = await store.loadSnapshot();
    return GiftEventCoordinator._(
      store: store,
      processor: GiftEventProcessor(
        commonMsgIdVerified: commonMsgIdVerified,
      ),
      jobFactory: jobFactory,
      snapshot: snapshot,
    );
  }

  GiftProcessorSnapshot get snapshot => _snapshot;

  /// Completes after every event/room-cleanup operation already enqueued.
  Future<void> drain() => _tail;

  Future<GiftEventCommitResult> accept(NormalizedGiftEvent event) {
    final completer = Completer<GiftEventCommitResult>();
    _tail = _tail.then((_) async {
      try {
        final result = await store.commitEvent(
          event: event,
          processor: processor,
          jobFactory: jobFactory,
          currentSnapshot: _snapshot,
        );
        // The database commit has completed before this assignment.
        _snapshot = result.snapshot;
        completer.complete(result);
      } on Object catch (error, stackTrace) {
        // A failed transaction leaves the last committed memory snapshot alone.
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  /// Called only from LiveConnector.liveEnded, not from connectionStates.
  Future<void> clearEndedRoom(String roomId) {
    final completer = Completer<void>();
    _tail = _tail.then((_) async {
      try {
        _snapshot = await store.clearEndedRoom(
          roomId,
          currentSnapshot: _snapshot,
        );
        completer.complete();
      } on Object catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }
}
