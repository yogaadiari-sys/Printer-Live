import 'normalized_gift_event.dart';

enum LiveConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  failed,
}

/// Platform-neutral boundary for the single active LIVE connection.
///
/// Print queues, jobs, rendering, and UI must depend on this contract rather
/// than on PirateTok classes or decoded package maps.
abstract interface class LiveConnector {
  Stream<LiveConnectionState> get connectionStates;
  Stream<NormalizedGiftEvent> get giftEvents;

  /// Room IDs whose LIVE session ended normally, distinct from network loss.
  Stream<String> get liveEnded;

  Stream<Object> get errors;

  Future<void> connect({required String username});
  Future<void> disconnect();
  Future<void> dispose();
}
