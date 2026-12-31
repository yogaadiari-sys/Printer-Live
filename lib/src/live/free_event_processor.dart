import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'normalized_live_activity_event.dart';

enum FreeActivityCommitStatus {
  requestCreated,
  noNewLikeMilestone,
  duplicateViewerClaim,
  viewerIdentityMissing,
  likeTotalMissing,
  disabled,
}

/// A normalized free-print intent. It is not a queued PrintJob and cannot
/// start printing by itself; M3 will place it into the single print queue.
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
    final sourceKey = jsonEncode([roomId, kind.name, viewerSessionHash]);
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
    final sourceKey = jsonEncode([roomId, 'like', milestone]);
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
    this.previousLikeTotal,
    this.currentLikeTotal,
  });

  final FreeActivityCommitStatus status;
  final bool printingEnabled;
  final List<FreePrintRequest> requests;
  final int? previousLikeTotal;
  final int? currentLikeTotal;

  bool get createdRequests => requests.isNotEmpty;
}

String _stableFreeRequestId(String sourceKey) {
  final digest = sha256.convert(utf8.encode(sourceKey)).toString();
  return 'free-$digest';
}
