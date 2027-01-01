import 'dart:async';

import 'package:sqflite_common/sqlite_api.dart';

import 'free_event_processor.dart';
import 'gift_event_store.dart';
import 'live_connector.dart';
import 'normalized_gift_event.dart';
import 'normalized_live_activity_event.dart';
import 'print_job.dart';
import 'tiktok_gift_coin_price_catalog.dart';

/// Owns the one active LIVE connector and its durable event-processing path.
///
/// The manager intentionally does not expose a switch for message-identity
/// verification. commonMsgIdVerified remains false until real LIVE evidence
/// is sufficient; gift events can be observed but cannot create PrintJobs.
final class LiveSessionManager {
  LiveSessionManager._({
    required LiveConnector connector,
    required SqliteGiftEventStore store,
    required GiftEventCoordinator coordinator,
  })  : _connector = connector,
        _store = store,
        _coordinator = coordinator {
    _attach();
  }

  final LiveConnector _connector;
  final SqliteGiftEventStore _store;
  final GiftEventCoordinator _coordinator;

  final _giftResults = StreamController<GiftEventCommitResult>.broadcast();
  final _freeActivityResults =
      StreamController<FreeActivityCommitResult>.broadcast();
  final _sessionEnded = StreamController<String>.broadcast();
  final _errors = StreamController<Object>.broadcast();

  late final StreamSubscription<NormalizedGiftEvent> _giftSubscription;
  late final StreamSubscription<NormalizedLiveActivityEvent>
      _activitySubscription;
  late final StreamSubscription<String> _liveEndedSubscription;
  late final StreamSubscription<Object> _errorSubscription;

  final Set<String> _endingRooms = <String>{};
  Future<void> _activityTail = Future<void>.value();
  bool _connectStarted = false;
  bool _disposed = false;
  Future<void>? _disposeFuture;

  /// Opens SQLite once, restores combo state once, then creates one owner.
  ///
  /// This factory deliberately leaves GiftEventCoordinator's identity
  /// verification at its fail-closed default (false).
  static Future<LiveSessionManager> open({
    required LiveConnector connector,
    required DatabaseFactory databaseFactory,
    required String databasePath,
    PrintJobFactory? jobFactory,
    TikTokGiftCatalogFetcher? catalogFetcher,
    Duration catalogRequestTimeout =
        TikTokGiftCoinPriceCatalog.defaultRequestTimeout,
  }) async {
    final store = await SqliteGiftEventStore.open(
      databaseFactory: databaseFactory,
      path: databasePath,
    );
    try {
      final selectedJobFactory = jobFactory ??
          PrintJobFactory(
            coinPrices: await TikTokGiftCoinPriceCatalog.load(
              cacheStore: store,
              fetcher: catalogFetcher,
              requestTimeout: catalogRequestTimeout,
            ),
          );
      final coordinator = await GiftEventCoordinator.open(
        store: store,
        jobFactory: selectedJobFactory,
        commonMsgIdVerified: false,
      );
      return LiveSessionManager._(
        connector: connector,
        store: store,
        coordinator: coordinator,
      );
    } on Object {
      await store.close();
      rethrow;
    }
  }

  Stream<LiveConnectionState> get connectionStates =>
      _connector.connectionStates;

  Stream<NormalizedLiveActivityEvent> get activityEvents =>
      _connector.activityEvents;

  /// Results from the normalized gift stream after ordered SQLite processing.
  Stream<GiftEventCommitResult> get giftResults => _giftResults.stream;

  /// Free print intents are normalized outputs, not queued jobs or auto-print.
  Stream<FreeActivityCommitResult> get freeActivityResults =>
      _freeActivityResults.stream;

  Future<FreeActivitySettings> getFreeEventSettings() =>
      _store.getFreeEventSettings();

  Future<void> setFreeEventEnabled(
    LiveActivityKind kind,
    bool enabled,
  ) =>
      _store.setFreeEventEnabled(kind, enabled);

  /// Compatibility helpers for callers that intentionally change every
  /// Free category at once. Normal settings use the individual category API.
  Future<bool> getFreeEventsEnabled() => _store.getFreeEventsEnabled();

  Future<void> setFreeEventsEnabled(bool enabled) =>
      _store.setFreeEventsEnabled(enabled);

  Future<PrintQueueSettings> getPrintQueueSettings() =>
      _store.getPrintQueueSettings();

  Future<void> setPrintQueueSettings(PrintQueueSettings settings) =>
      _store.setPrintQueueSettings(settings);

  /// Emitted only after an explicit LIVE-ended signal has cleared that room.
  Stream<String> get sessionEnded => _sessionEnded.stream;

  Stream<Object> get errors => _errors.stream;

  Future<void> connect({required String username}) async {
    _ensureOpen();
    if (_connectStarted) {
      throw StateError('A LiveSessionManager can connect only once.');
    }
    _connectStarted = true;
    await _connector.connect(username: username);
  }

  /// Network disconnect does not clear message identity or combo progress.
  Future<void> disconnect() async {
    if (_disposed) return;
    await _connector.disconnect();
  }

  /// Waits for all gift, Free activity, and LIVE-ended operations received.
  Future<void> drain() => Future.wait<void>([
        _coordinator.drain(),
        _activityTail,
      ]);

  void _attach() {
    _giftSubscription = _connector.giftEvents.listen(
      _onGift,
      onError: (Object error, StackTrace stackTrace) => _reportError(error),
    );
    _activitySubscription = _connector.activityEvents.listen(
      _onActivity,
      onError: (Object error, StackTrace stackTrace) => _reportError(error),
    );
    _liveEndedSubscription = _connector.liveEnded.listen(
      _onLiveEnded,
      onError: (Object error, StackTrace stackTrace) => _reportError(error),
    );
    _errorSubscription = _connector.errors.listen(
      _reportError,
      onError: (Object error, StackTrace stackTrace) => _reportError(error),
    );
  }

  void _onGift(NormalizedGiftEvent event) {
    if (_disposed) return;
    final roomId = event.roomId.trim();
    if (roomId.isEmpty) {
      _reportError(StateError('Normalized gift event has no room ID.'));
      return;
    }
    if (_endingRooms.contains(roomId)) return;

    unawaited(
      _coordinator.accept(event).then<void>(
        (result) {
          if (!_disposed) _giftResults.add(result);
        },
        onError: (Object error, StackTrace stackTrace) {
          _reportError(error);
        },
      ),
    );
  }

  void _onActivity(NormalizedLiveActivityEvent event) {
    if (_disposed) return;
    final roomId = event.roomId.trim();
    if (roomId.isEmpty) {
      _reportError(StateError('Normalized activity event has no room ID.'));
      return;
    }
    if (_endingRooms.contains(roomId)) return;

    _activityTail = _activityTail.then((_) async {
      try {
        // Events accepted before LIVE-ended are committed before claims clear.
        final result = await _store.commitFreeActivity(event);
        if (!_disposed) _freeActivityResults.add(result);
      } on Object catch (error) {
        _reportError(error);
      }
    });
  }

  void _onLiveEnded(String roomId) {
    if (_disposed) return;
    final cleanRoomId = roomId.trim();
    if (cleanRoomId.isEmpty) {
      _reportError(StateError('LIVE-ended signal has no room ID.'));
      return;
    }

    // Gate later events. Drain prior gift/activity work, then clear room state.
    if (!_endingRooms.add(cleanRoomId)) return;
    final giftCleanup = _coordinator.clearEndedRoom(cleanRoomId);
    _activityTail = _activityTail.then((_) async {
      try {
        await giftCleanup;
        await _store.clearFreeEventState(cleanRoomId);
        if (!_disposed) _sessionEnded.add(cleanRoomId);
      } on Object catch (error) {
        // Keep the room gated: a failed cleanup must not reopen it.
        _reportError(error);
      }
    });
  }

  void _reportError(Object error) {
    if (!_disposed && !_errors.isClosed) _errors.add(error);
  }

  void _ensureOpen() {
    if (_disposed) throw StateError('LiveSessionManager has been disposed.');
  }

  Future<void> dispose() {
    final existing = _disposeFuture;
    if (existing != null) return existing;
    _disposed = true;
    final future = _disposeInternal();
    _disposeFuture = future;
    return future;
  }

  Future<void> _disposeInternal() async {
    await _giftSubscription.cancel();
    await _activitySubscription.cancel();
    await _liveEndedSubscription.cancel();
    await _errorSubscription.cancel();

    try {
      await _connector.disconnect();
    } finally {
      try {
        await Future.wait<void>([_coordinator.drain(), _activityTail]);
      } finally {
        try {
          await _connector.dispose();
        } finally {
          await _store.close();
          await _giftResults.close();
          await _freeActivityResults.close();
          await _sessionEnded.close();
          await _errors.close();
        }
      }
    }
  }
}
