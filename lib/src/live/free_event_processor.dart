import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'normalized_live_activity_event.dart';
import 'print_job.dart';

enum FreeActivityCommitStatus {
  requestCreated,
  noNewLikeMilestone,
  duplicateViewerClaim,
  viewerIdentityMissing,
  likeTotalMissing,
  disabled,
  queueCapacityExceeded,
}

/// Independent persisted switches for each Free activity category.
class FreeActivitySettings {
  const FreeActivitySettings({
    this.joinEnabled = false,
    this.followEnabled = false,
    this.shareEnabled = false,
    this.commentEnabled = false,
    this.likeEnabled = false,
  });

  final bool joinEnabled;
  final bool followEnabled;
  final bool shareEnabled;
  final bool commentEnabled;
  final bool likeEnabled;

  bool get allEnabled =>
      joinEnabled &&
      followEnabled &&
      shareEnabled &&
      commentEnabled &&
      likeEnabled;

  bool isEnabled(LiveActivityKind kind) {
    switch (kind) {
      case LiveActivityKind.join:
        return joinEnabled;
      case LiveActivityKind.follow:
        return followEnabled;
      case LiveActivityKind.share:
        return shareEnabled;
      case LiveActivityKind.comment:
        return commentEnabled;
      case LiveActivityKind.like:
        return likeEnabled;
    }
  }

  FreeActivitySettings withCategory(LiveActivityKind kind, bool enabled) {
    return FreeActivitySettings(
      joinEnabled: kind == LiveActivityKind.join ? enabled : joinEnabled,
      followEnabled: kind == LiveActivityKind.follow ? enabled : followEnabled,
      shareEnabled: kind == LiveActivityKind.share ? enabled : shareEnabled,
      commentEnabled:
          kind == LiveActivityKind.comment ? enabled : commentEnabled,
      likeEnabled: kind == LiveActivityKind.like ? enabled : likeEnabled,
    );
  }

  Map<String, Object> toDatabaseValues() => {
        'join_enabled': joinEnabled ? 1 : 0,
        'follow_enabled': followEnabled ? 1 : 0,
        'share_enabled': shareEnabled ? 1 : 0,
        'comment_enabled': commentEnabled ? 1 : 0,
        'like_enabled': likeEnabled ? 1 : 0,
      };

  factory FreeActivitySettings.fromDatabaseRow(Map<String, Object?> row) {
    return FreeActivitySettings(
      joinEnabled: (row['join_enabled'] as int? ?? 0) == 1,
      followEnabled: (row['follow_enabled'] as int? ?? 0) == 1,
      shareEnabled: (row['share_enabled'] as int? ?? 0) == 1,
      commentEnabled: (row['comment_enabled'] as int? ?? 0) == 1,
      likeEnabled: (row['like_enabled'] as int? ?? 0) == 1,
    );
  }
}

/// A normalized Free-print intent. The store converts it into a persistent
/// PrintJob in the same transaction as its claim or Like progress update.
class FreePrintRequest {
  const FreePrintRequest._({
    required this.id,
    required this.roomId,
    required this.kind,
    required this.createdAtMs,
    required this.profileTemplateId,
    this.viewerSessionHash,
    this.likeMilestone,
  });

  final String id;
  final String roomId;
  final LiveActivityKind kind;
  final int createdAtMs;
  final String profileTemplateId;
  final String? viewerSessionHash;
  final int? likeMilestone;

  factory FreePrintRequest.forViewer({
    required String roomId,
    required LiveActivityKind kind,
    required String viewerSessionHash,
    required int createdAtMs,
  }) {
    final sourceKey =
        jsonEncode([roomId, kind.name, viewerSessionHash, createdAtMs]);
    return FreePrintRequest._(
      id: _stableFreeRequestId(sourceKey),
      roomId: roomId,
      kind: kind,
      createdAtMs: createdAtMs,
      profileTemplateId: '01_free_classic',
      viewerSessionHash: viewerSessionHash,
    );
  }

  factory FreePrintRequest.forLikeMilestone({
    required String roomId,
    required int milestone,
    required int createdAtMs,
  }) {
    final sourceKey = jsonEncode([roomId, 'like', milestone, createdAtMs]);
    return FreePrintRequest._(
      id: _stableFreeRequestId(sourceKey),
      roomId: roomId,
      kind: LiveActivityKind.like,
      createdAtMs: createdAtMs,
      profileTemplateId: '01_free_classic',
      likeMilestone: milestone,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'roomId': roomId,
        'kind': kind.name,
        'createdAtMs': createdAtMs,
        'profileTemplateId': profileTemplateId,
        'viewerSessionHash': viewerSessionHash,
        'likeMilestone': likeMilestone,
      };
}

class FreeActivityCommitResult {
  const FreeActivityCommitResult({
    required this.status,
    required this.printingEnabled,
    this.requests = const [],
    this.createdJobs = const [],
    this.previousLikeTotal,
    this.currentLikeTotal,
  });

  final FreeActivityCommitStatus status;
  final bool printingEnabled;
  final List<FreePrintRequest> requests;
  final List<PrintJob> createdJobs;
  final int? previousLikeTotal;
  final int? currentLikeTotal;

  bool get createdRequests => createdJobs.isNotEmpty;
}

String _stableFreeRequestId(String sourceKey) {
  final digest = sha256.convert(utf8.encode(sourceKey)).toString();
  return 'free-$digest';
}
