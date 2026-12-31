import 'normalized_gift_event.dart';

enum GiftProcessStatus {
  accepted,
  noNewGiftUnits,
  duplicateMessage,
  messageIdentityNotVerified,
  messageIdentityMissing,
  invalidGiftPayload,
  invalidComboIdentity,
  comboAlreadyFinalized,
  comboCountRegressed,
}

class GiftProcessingResult {
  const GiftProcessingResult({
    required this.status,
    this.giftUnits = 0,
    this.sourceDiamondUnits,
  });

  final GiftProcessStatus status;

  /// Newly observed gift units. Zero means no print quantity may be created.
  final int giftUnits;

  /// Raw source Diamonds for these new units, when supplied by the payload.
  /// This is intentionally not a Coins price.
  final int? sourceDiamondUnits;

  bool get accepted => status == GiftProcessStatus.accepted;
}

class GiftComboProgress {
  const GiftComboProgress({
    required this.lastRepeatCount,
    required this.isFinal,
  });

  final int lastRepeatCount;
  final bool isFinal;

  Map<String, Object> toJson() => {
        'lastRepeatCount': lastRepeatCount,
        'isFinal': isFinal,
      };
}

/// Serializable state that must be saved with the print-job transaction.
///
/// A production store must persist this snapshot atomically with any jobs
/// created from the result. This in-memory processor alone is not crash-safe.
class GiftProcessorSnapshot {
  GiftProcessorSnapshot({
    Set<String> processedMessageKeys = const {},
    Map<String, GiftComboProgress> comboProgress = const {},
  })  : processedMessageKeys = Set.unmodifiable(processedMessageKeys),
        comboProgress = Map.unmodifiable(comboProgress);

  final Set<String> processedMessageKeys;
  final Map<String, GiftComboProgress> comboProgress;

  Map<String, Object> toJson() => {
        'processedMessageKeys': processedMessageKeys.toList(),
        'comboProgress': comboProgress.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
      };

  factory GiftProcessorSnapshot.fromJson(Map<String, dynamic> json) {
    final messageValues = json['processedMessageKeys'];
    final messages = <String>{};
    if (messageValues is List) {
      for (final value in messageValues) {
        if (value is String && value.isNotEmpty) messages.add(value);
      }
    }

    final combos = <String, GiftComboProgress>{};
    final rawCombos = json['comboProgress'];
    if (rawCombos is Map) {
      for (final entry in rawCombos.entries) {
        if (entry.key is! String || entry.value is! Map) continue;
        final value = entry.value as Map;
        final count = value['lastRepeatCount'];
        final isFinal = value['isFinal'];
        if (count is int && count >= 0 && isFinal is bool) {
          combos[entry.key as String] = GiftComboProgress(
            lastRepeatCount: count,
            isFinal: isFinal,
          );
        }
      }
    }

    return GiftProcessorSnapshot(
      processedMessageKeys: messages,
      comboProgress: combos,
    );
  }
}

/// Counts only newly observed gift units, after message-level deduplication.
///
/// [commonMsgIdVerified] must remain false until real LIVE captures prove that
/// common.msgId is populated and stable for the same message. No other ID is
/// silently substituted when this check is false.
class GiftEventProcessor {
  GiftEventProcessor({
    required this.commonMsgIdVerified,
    GiftProcessorSnapshot? snapshot,
  })  : _processedMessageKeys =
            Set<String>.of(snapshot?.processedMessageKeys ?? const {}),
        _comboProgress = Map<String, GiftComboProgress>.of(
          snapshot?.comboProgress ?? const {},
        );

  final bool commonMsgIdVerified;
  final Set<String> _processedMessageKeys;
  final Map<String, GiftComboProgress> _comboProgress;

  GiftProcessingResult process(NormalizedGiftEvent event) {
    if (!commonMsgIdVerified) {
      return const GiftProcessingResult(
        status: GiftProcessStatus.messageIdentityNotVerified,
      );
    }

    final commonMsgId = event.commonMsgId?.trim();
    if (event.roomId.trim().isEmpty ||
        commonMsgId == null ||
        commonMsgId.isEmpty ||
        commonMsgId == '0') {
      return const GiftProcessingResult(
        status: GiftProcessStatus.messageIdentityMissing,
      );
    }

    if (event.giftId <= 0 || event.giftType < 0) {
      return const GiftProcessingResult(
        status: GiftProcessStatus.invalidGiftPayload,
      );
    }

    if (event.isCombo &&
        (event.groupId == null ||
            event.groupId == 0 ||
            event.repeatCount <= 0 ||
            event.senderUserId == null ||
            event.senderUserId!.isEmpty)) {
      return const GiftProcessingResult(
        status: GiftProcessStatus.invalidComboIdentity,
      );
    }

    final messageKey = '${event.roomId.trim()}|$commonMsgId';
    if (_processedMessageKeys.contains(messageKey)) {
      return const GiftProcessingResult(
        status: GiftProcessStatus.duplicateMessage,
      );
    }

    // Record this transport message before doing combo-delta processing.
    _processedMessageKeys.add(messageKey);

    if (!event.isCombo) {
      return GiftProcessingResult(
        status: GiftProcessStatus.accepted,
        giftUnits: 1,
        sourceDiamondUnits: event.diamondCountPerUnit,
      );
    }

    final comboKey = _comboKey(event);
    final previous = _comboProgress[comboKey];

    if (previous?.isFinal == true) {
      return const GiftProcessingResult(
        status: GiftProcessStatus.comboAlreadyFinalized,
      );
    }

    if (previous != null && event.repeatCount < previous.lastRepeatCount) {
      return const GiftProcessingResult(
        status: GiftProcessStatus.comboCountRegressed,
      );
    }

    final previousCount = previous?.lastRepeatCount ?? 0;
    final delta = event.repeatCount - previousCount;
    _comboProgress[comboKey] = GiftComboProgress(
      lastRepeatCount: event.repeatCount,
      isFinal: event.repeatEnd == 1,
    );

    if (delta <= 0) {
      return const GiftProcessingResult(
        status: GiftProcessStatus.noNewGiftUnits,
      );
    }

    return GiftProcessingResult(
      status: GiftProcessStatus.accepted,
      giftUnits: delta,
      sourceDiamondUnits: event.diamondCountPerUnit == null
          ? null
          : event.diamondCountPerUnit! * delta,
    );
  }

  GiftProcessorSnapshot exportSnapshot() => GiftProcessorSnapshot(
        processedMessageKeys: _processedMessageKeys,
        comboProgress: _comboProgress,
      );

  /// Clear a room only after the application has confirmed that its LIVE
  /// session ended. A network reconnect must not call this method.
  void clearRoom(String roomId) {
    final prefix = '${roomId.trim()}|';
    _processedMessageKeys.removeWhere((key) => key.startsWith(prefix));
    _comboProgress.removeWhere((key, _) => key.startsWith(prefix));
  }

  static String _comboKey(NormalizedGiftEvent event) =>
      '${event.roomId.trim()}|${event.senderUserId}|${event.giftId}|${event.groupId}';
}
