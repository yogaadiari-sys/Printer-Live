enum LiveActivityKind { follow, share, like, comment, join }

/// Privacy-minimized activity. Viewer IDs and comment text are never exposed.
class NormalizedLiveActivityEvent {
  const NormalizedLiveActivityEvent({
    required this.roomId,
    required this.kind,
    required this.hasActor,
    required this.hasContent,
    this.likeCount,
    this.likeTotal,
    this.viewerSessionHash,
    this.responseMessageMsgId,
    this.pushFrameLogId,
  });

  final String roomId;
  final LiveActivityKind kind;

  /// Presence only; never contains a viewer ID, username, or display name.
  final bool hasActor;

  /// Presence only; the comment body itself is discarded by the adapter.
  final bool hasContent;

  /// Reported Like count and aggregate total, only for Like events.
  final int? likeCount;
  final int? likeTotal;

  /// Session-scoped hash only; the raw viewer ID is discarded by the adapter.
  final String? viewerSessionHash;

  /// Envelope identifiers are retained separately for diagnostic comparison.
  final String? responseMessageMsgId;
  final String? pushFrameLogId;
}
