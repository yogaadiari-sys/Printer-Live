import 'normalized_gift_event.dart';
import 'normalized_live_activity_event.dart';

enum LiveConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  failed,
}

/// Platform-neutral boundary for the single active LIVE connection.
abstract interface class LiveConnector {
  Stream<LiveConnectionState> get connectionStates;
  Stream<NormalizedGiftEvent> get giftEvents;

  /// Privacy-minimized Follow, Share, Like, Comment, and Join activity.
  Stream<NormalizedLiveActivityEvent> get activityEvents;

  /// Room IDs whose LIVE session ended normally, distinct from network loss.
  Stream<String> get liveEnded;

  Stream<Object> get errors;

  Future<void> connect({required String username});
  Future<void> disconnect();
  Future<void> dispose();
}
