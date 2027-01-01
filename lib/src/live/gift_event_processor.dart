import 'dart:convert';

import 'normalized_gift_event.dart';

enum GiftProcessStatus {
  accepted,
  noNewGiftUnits,
  duplicateMessage,
  messageIdentityNotVerified,
  messageIdentityMissing,
  invalidGiftPayload,
  invalidComboIdentity,
  invalidComboPayload,
  comboAlreadyFinalized,
  comboCountRegressed,
  queueCapacityExceeded,
}

class GiftComboProgress {
  const GiftComboProgress({
    required this.roomId,
    required this.senderUserId,
    required this.giftId,
    required this.groupId,
    required this.lastRepeatCount,
    required this.isFinal,
  });

  final String roomId;
  final String senderUserId;
  final int giftId;
  final int groupId;
  final int lastRepeatCount;
  final bool isFinal;

  String get key => GiftEventProcessor.comboKey(
        roomId: roomId,
        senderUserId: senderUserId,
        giftId: giftId,
        groupId: groupId,
      );

  Map<String, Object> toJson() => {
        'roomId': roomId,
        'senderUserId': senderUserId,
        'giftId': giftId,
        'groupId': groupId,
        'lastRepeatCount': lastRepeatCount,
        'isFinal': isFinal,
      };

  factory GiftComboProgress.fromJson(Map<String, dynamic> json) {
    return GiftComboProgress(
      roomId: json['roomId'] as String,
      senderUserId: json['senderUserId'] as String,
      giftId: json['giftId'] as int,
      groupId: json['groupId'] as int,
      lastRepeatCount: json['lastRepeatCount'] as int,
      isFinal: json['isFinal'] as bool,
    );
  }
}

/// Immutable combo state loaded from the durable store.
///
/// Message IDs are deliberately not held in this snapshot. SQLite's unique
/// processed-message table is the durable deduplication authority, so a long
/// LIVE does not require keeping every message ID in Dart memory.
class GiftProcessorSnapshot {
  GiftProcessorSnapshot({
    Map<String, GiftComboProgress> comboProgress = const {},
  }) : comboProgress = Map.unmodifiable(comboProgress);

  final Map<String, GiftComboProgress> comboProgress;

  GiftProcessorSnapshot withoutRoom(String roomId) {
    final cleanRoomId = roomId.trim();
    return GiftProcessorSnapshot(
      comboProgress: {
        for (final entry in comboProgress.entries)
          if (entry.value.roomId != cleanRoomId) entry.key: entry.value,
      },
    );
  }

  Map<String, Object> toJson() => {
        'comboProgress': comboProgress.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
      };

  factory GiftProcessorSnapshot.fromJson(Map<String, dynamic> json) {
    final result = <String, GiftComboProgress>{};
    final raw = json['comboProgress'];
    if (raw is Map) {
      for (final entry in raw.entries) {
        if (entry.key is! String || entry.value is! Map) continue;
        try {
          final value = GiftComboProgress.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
          );
          final senderUserId = value.senderUserId.trim();
          if (value.roomId.trim().isNotEmpty &&
              senderUserId.isNotEmpty &&
              senderUserId != '0' &&
              value.giftId > 0 &&
              value.groupId > 0 &&
              value.lastRepeatCount > 0) {
            result[entry.key as String] = value;
          }
        } on Object {
          // Ignore malformed persisted combo rows; never invent a count.
        }
      }
    }
    return GiftProcessorSnapshot(comboProgress: result);
  }
}

/// Pure transition proposal. It does not modify memory or the database.
///
/// The store persists message identity, any combo update, and every generated
/// PrintJob in one transaction. The coordinator publishes [nextSnapshot]
/// only after that transaction has completed successfully.
class GiftProcessingPlan {
  const GiftProcessingPlan({
    required this.status,
    required this.giftUnits,
    required this.sourceDiamondUnits,
    required this.messageKey,
    required this.shouldPersistMessage,
    required this.nextSnapshot,
    this.firstUnitOrdinal,
    this.comboProgressUpdate,
  });

  final GiftProcessStatus status;
  final int giftUnits;
  final int? sourceDiamondUnits;
  final String? messageKey;
  final bool shouldPersistMessage;
  final GiftProcessorSnapshot nextSnapshot;

  /// First cumulative combo unit represented by this event.
  ///
  /// For a combo update from repeatCount 2 to 4, this is 3; two PrintJobs are
  /// then generated for unit ordinals 3 and 4. A non-combo gift uses ordinal 1.
  final int? firstUnitOrdinal;
  final GiftComboProgress? comboProgressUpdate;
}

class GiftEventProcessor {
  const GiftEventProcessor({required this.commonMsgIdVerified});

  /// Must remain false until actual LIVE captures establish msgId behaviour.
  final bool commonMsgIdVerified;

  /// Calculates a proposed transition from an immutable, previously committed
  /// snapshot. Calling this method has no side effects.
  GiftProcessingPlan prepare(
    NormalizedGiftEvent event, {
    required GiftProcessorSnapshot snapshot,
  }) {
    if (!commonMsgIdVerified) {
      return _unchanged(
        GiftProcessStatus.messageIdentityNotVerified,
        snapshot,
      );
    }

    final roomId = event.roomId.trim();
    final commonMsgId = event.commonMsgId?.trim();
    if (roomId.isEmpty ||
        commonMsgId == null ||
        commonMsgId.isEmpty ||
        commonMsgId == '0') {
      return _unchanged(
        GiftProcessStatus.messageIdentityMissing,
        snapshot,
      );
    }

    final messageKey = createMessageKey(roomId, commonMsgId);

    if (event.giftId <= 0 || event.giftType < 0) {
      return _unchanged(
        GiftProcessStatus.invalidGiftPayload,
        snapshot,
        messageKey: messageKey,
        shouldPersistMessage: true,
      );
    }

    final groupId = event.groupId;
    final senderUserId = event.senderUserId?.trim();
    if (event.isCombo &&
        (groupId == null ||
            groupId <= 0 ||
            senderUserId == null ||
            senderUserId.isEmpty ||
            senderUserId == '0')) {
      return _unchanged(
        GiftProcessStatus.invalidComboIdentity,
        snapshot,
        messageKey: messageKey,
        shouldPersistMessage: true,
      );
    }

    if (event.isCombo &&
        (event.repeatCount <= 0 ||
            (event.repeatEnd != 0 && event.repeatEnd != 1))) {
      return _unchanged(
        GiftProcessStatus.invalidComboPayload,
        snapshot,
        messageKey: messageKey,
        shouldPersistMessage: true,
      );
    }

    if (!event.isCombo) {
      return GiftProcessingPlan(
        status: GiftProcessStatus.accepted,
        giftUnits: 1,
        sourceDiamondUnits: event.diamondCountPerUnit,
        messageKey: messageKey,
        shouldPersistMessage: true,
        nextSnapshot: snapshot,
        firstUnitOrdinal: 1,
      );
    }

    final comboSenderUserId = senderUserId!;
    final comboGroupId = groupId!;
    final comboProgressKey = GiftEventProcessor.comboKey(
      roomId: roomId,
      senderUserId: comboSenderUserId,
      giftId: event.giftId,
      groupId: comboGroupId,
    );
    final previous = snapshot.comboProgress[comboProgressKey];

    // groupId reuse after a final update is not yet understood from real LIVE
    // data. Fail closed instead of guessing whether this is a new combo.
    if (previous?.isFinal == true) {
      return _unchanged(
        GiftProcessStatus.comboAlreadyFinalized,
        snapshot,
        messageKey: messageKey,
        shouldPersistMessage: true,
      );
    }

    if (previous != null && event.repeatCount < previous.lastRepeatCount) {
      return _unchanged(
        GiftProcessStatus.comboCountRegressed,
        snapshot,
        messageKey: messageKey,
        shouldPersistMessage: true,
      );
    }

    final previousCount = previous?.lastRepeatCount ?? 0;
    final delta = event.repeatCount - previousCount;
    final progress = GiftComboProgress(
      roomId: roomId,
      senderUserId: comboSenderUserId,
      giftId: event.giftId,
      groupId: comboGroupId,
      lastRepeatCount: event.repeatCount,
      isFinal: event.repeatEnd == 1,
    );
    final nextSnapshot = GiftProcessorSnapshot(
      comboProgress: {
        ...snapshot.comboProgress,
        comboProgressKey: progress,
      },
    );

    if (delta <= 0) {
      return GiftProcessingPlan(
        status: GiftProcessStatus.noNewGiftUnits,
        giftUnits: 0,
        sourceDiamondUnits: 0,
        messageKey: messageKey,
        shouldPersistMessage: true,
        nextSnapshot: nextSnapshot,
        comboProgressUpdate: progress,
      );
    }

    return GiftProcessingPlan(
      status: GiftProcessStatus.accepted,
      giftUnits: delta,
      sourceDiamondUnits: event.diamondCountPerUnit == null
          ? null
          : event.diamondCountPerUnit! * delta,
      messageKey: messageKey,
      shouldPersistMessage: true,
      nextSnapshot: nextSnapshot,
      firstUnitOrdinal: previousCount + 1,
      comboProgressUpdate: progress,
    );
  }

  static String createMessageKey(String roomId, String commonMsgId) {
    final room = roomId.trim();
    final message = commonMsgId.trim();
    return room.length.toString() +
        ':' +
        room +
        ':' +
        message.length.toString() +
        ':' +
        message;
  }

  static String comboKey({
    required String roomId,
    required String senderUserId,
    required int giftId,
    required int groupId,
  }) {
    return jsonEncode([
      roomId.trim(),
      senderUserId.trim(),
      giftId,
      groupId,
    ]);
  }

  static GiftProcessingPlan _unchanged(
    GiftProcessStatus status,
    GiftProcessorSnapshot snapshot, {
    String? messageKey,
    bool shouldPersistMessage = false,
  }) {
    return GiftProcessingPlan(
      status: status,
      giftUnits: 0,
      sourceDiamondUnits: null,
      messageKey: messageKey,
      shouldPersistMessage: shouldPersistMessage,
      nextSnapshot: snapshot,
    );
  }
}
